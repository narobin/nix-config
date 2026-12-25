{
  lib,
  config,
  pkgs,
  options,
  ...
}:
let
  cfg = config.my.users;
  enabledUsers = lib.filterAttrs (_: inst: inst.enable) cfg.users;
  primaryUsers = lib.filterAttrs (_: inst: inst.isPrimary) enabledUsers;
  primaryUserNames = lib.attrNames primaryUsers;
  inherit (pkgs.stdenv.hostPlatform) isLinux isDarwin;
  homeDir = username: if isDarwin then "/Users/${username}" else "/home/${username}";
in
{
  options.my.users = {
    users = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = {
            enable = lib.mkEnableOption "user on this host";

            isAdmin = lib.mkOption {
              type = lib.types.bool;
              default = false;
              description = "admin permissions for this user";
            };

            isPrimary = lib.mkOption {
              type = lib.types.bool;
              default = false;
              description = "set as system.primaryUser on Darwin when enabled";
            };

            extraGroups = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              default = [ ];
              example = [ "networkmanager" ];
              description = "extra groups to add to user on nixos";
            };

            name = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              example = "Bob Joe";
              description = "display name for this user";
            };

            uid = lib.mkOption {
              type = lib.types.nullOr lib.types.number;
              default = null;
              example = 1000;
              description = "UID for this user on Linux";
            };

            darwinUid = lib.mkOption {
              type = lib.types.nullOr lib.types.number;
              default = null;
              example = 501;
              description = "UID for this user on Darwin (left unmanaged when null)";
            };

            hashedPasswordFile = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "optionally set the user's password on nixos hosts";
            };

            sshKeyFiles = lib.mkOption {
              type = lib.types.listOf lib.types.path;
              default = [ ];
              description = "list of public key files which the user may log in with";
            };

            homeImports = lib.mkOption {
              type = lib.types.listOf lib.types.path;
              default = [ ];
              description = "list of home manager modules to import for this user";
            };

            idm = {
              mailAddresses = lib.mkOption {
                type = lib.types.listOf lib.types.str;
                default = [ ];
                example = [ "joe@example.com" ];
                description = "list of mail addresses for user";
              };

              groups = lib.mkOption {
                type = lib.types.listOf lib.types.str;
                default = [ ];
                example = [ "tailnet_users" ];
                description = "list of idm groups to add user to";
              };
            };
          };
        }
      );
      default = { };
      description = "User declarations for kanidm and local accounts";
    };
  };

  config = {
    assertions =
      lib.optionals isLinux (
        lib.mapAttrsToList (name: inst: {
          assertion = inst.uid != null;
          message = "uid must be set for ${name}";
        }) enabledUsers
      )
      ++ lib.optionals (options ? system.primaryUser) [
        {
          assertion = lib.length primaryUserNames <= 1;
          message = "at most one enabled user may set isPrimary = true on Darwin";
        }
      ]
      ++ lib.optionals (options ? services.kanidm.provision && config.services.kanidm.provision.enable) (
        lib.concatLists (
          lib.mapAttrsToList (
            name: inst:
            map (group: {
              assertion = config.services.kanidm.provision.groups ? ${group};
              message = "user '${name}' references undefined Kanidm group '${group}'";
            }) inst.idm.groups
          ) cfg.users
        )
      );

    users.users = lib.mapAttrs (
      name: inst:
      let
        resolvedUid = if isDarwin then inst.darwinUid else inst.uid;
      in
      {
        home = homeDir name;
        description = lib.mkIf (inst.name != null) inst.name;
        shell = pkgs.zsh;
        openssh.authorizedKeys.keyFiles = inst.sshKeyFiles;
        uid = lib.mkIf (resolvedUid != null) resolvedUid;
      }
      // lib.optionalAttrs isLinux {
        extraGroups = inst.extraGroups ++ lib.optionals inst.isAdmin [ "wheel" ];
        isNormalUser = true;
        hashedPasswordFile = lib.mkIf (inst.hashedPasswordFile != null) inst.hashedPasswordFile;
      }
    ) enabledUsers;

    home-manager.users = lib.mapAttrs (_: inst: {
      imports = inst.homeImports;
      programs.git.settings.user = {
        name = lib.mkIf (inst.name != null) (lib.mkDefault inst.name);
        email = lib.mkIf (inst.idm.mailAddresses != [ ]) (lib.mkDefault (lib.head inst.idm.mailAddresses));
      };
      # home.stateVersion = config.system.stateVersion;
    }) enabledUsers;
  }
  // lib.optionalAttrs (options ? system.primaryUser) {
    system.primaryUser = lib.mkIf (lib.length primaryUserNames == 1) (
      lib.mkDefault (lib.head primaryUserNames)
    );
  };
}
