{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.my.users;
  enabledUsers = lib.filterAttrs (_: inst: inst.enable) cfg.users;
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
              description = "UID for this user";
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
    assertions = lib.mapAttrsToList (name: inst: {
      assertion = inst.uid != null;
      message = "uid must be set for ${name}";
    }) enabledUsers;

    users.users = lib.mapAttrs (
      name: inst:
      {
        home = homeDir name;
        description = lib.mkIf (inst.name != null) inst.name;
        shell = pkgs.zsh;
        openssh.authorizedKeys.keyFiles = inst.sshKeyFiles;
        inherit (inst) uid;
      }
      // lib.optionalAttrs isLinux {
        extraGroups = inst.extraGroups ++ lib.optionals inst.isAdmin [ "wheel" ];
        isNormalUser = true;
        hashedPasswordFile = lib.mkIf (inst.hashedPasswordFile != null) inst.hashedPasswordFile;
      }
    ) enabledUsers;

    home-manager.users = lib.mapAttrs (_: inst: {
      imports = inst.homeImports;
      # home.stateVersion = config.system.stateVersion;
    }) enabledUsers;
  };
}
