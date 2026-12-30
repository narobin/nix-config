{
  lib,
  config,
  pkgs,
  options,
  inputs,
  ...
}:
let
  cfg = config.my.users;
  enabledUsers = lib.filterAttrs (_: inst: inst.enable) cfg.users;
  primaryUsers = lib.filterAttrs (_: inst: inst.isPrimary) enabledUsers;
  primaryUserNames = lib.attrNames primaryUsers;
  hostSyncthingEnabled = config.my.services.syncthing.enable;
  activeSyncthingUsers = lib.filterAttrs (
    _: inst:
    inst.syncthing.enable
    && config.my.hostName != null
    && (inst.syncthing.devices ? ${config.my.hostName})
  ) enabledUsers;
  inherit (pkgs.stdenv.hostPlatform) isLinux isDarwin;
  homeDir = username: if isDarwin then "/Users/${username}" else "/home/${username}";
in
{
  options.my.services.syncthing.enable = lib.mkEnableOption "per-user Syncthing support on this host";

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

            packages = lib.mkOption {
              type = lib.types.listOf lib.types.package;
              default = [ ];
              example = lib.literalExpression "[ pkgs.yq-go pkgs.sops ]";
              description = "Packages installed in this user's Home Manager profile on every host";
            };

            home = {
              common = lib.mkOption {
                type = lib.types.listOf lib.types.path;
                default = [ ];
                description = "Home Manager modules imported on every host for this user";
              };
              gui = lib.mkOption {
                type = lib.types.listOf lib.types.path;
                default = [ ];
                description = "Home Manager modules imported on GUI hosts for this user";
              };
              linuxGui = lib.mkOption {
                type = lib.types.listOf lib.types.path;
                default = [ ];
                description = "Home Manager modules imported on Linux GUI hosts for this user";
              };
              darwinGui = lib.mkOption {
                type = lib.types.listOf lib.types.path;
                default = [ ];
                description = "Home Manager modules imported on Darwin GUI hosts for this user";
              };
            };

            syncthing = {
              enable = lib.mkEnableOption "Syncthing for this user on Syncthing-enabled hosts";

              portOffset = lib.mkOption {
                type = lib.types.ints.unsigned;
                default = 0;
                description = "Port offset added to 22000 (sync), 21027 (discovery), and 8384 (GUI)";
              };

              sopsFile = lib.mkOption {
                type = lib.types.path;
                default = ../../profiles/workstation-shared/secrets.yaml;
                description = "Sops file containing syncthing/<user>/<host>/{cert,key} secrets";
              };

              devices = lib.mkOption {
                type = lib.types.attrsOf (
                  lib.types.submodule {
                    options.id = lib.mkOption {
                      type = lib.types.str;
                      description = "Syncthing device ID";
                    };
                  }
                );
                default = { };
                description = "Syncthing peer devices (hosts and personal devices) for this user";
              };

              folders = lib.mkOption {
                type = lib.types.attrsOf lib.types.anything;
                default = { };
                description = "Syncthing folders merged into services.syncthing.settings.folders";
              };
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
      )
      ++ lib.optionals hostSyncthingEnabled [
        {
          assertion =
            let
              offsets = lib.mapAttrsToList (_: inst: inst.syncthing.portOffset) activeSyncthingUsers;
            in
            lib.length offsets == lib.length (lib.unique offsets);
          message = "active Syncthing users on '${toString config.my.hostName}' must have unique syncthing.portOffset values";
        }
      ];

    sops.secrets = lib.mkIf (hostSyncthingEnabled && activeSyncthingUsers != { }) (
      lib.mkMerge (
        lib.mapAttrsToList (name: inst: {
          "syncthing/${name}/${config.my.hostName}/cert" = {
            inherit (inst.syncthing) sopsFile;
            owner = name;
          };
          "syncthing/${name}/${config.my.hostName}/key" = {
            inherit (inst.syncthing) sopsFile;
            owner = name;
          };
        }) activeSyncthingUsers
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
      imports =
        inst.home.common
        ++ lib.optionals config.my.profiles.core.enableGui inst.home.gui
        ++ lib.optionals (isLinux && config.my.profiles.core.enableGui) inst.home.linuxGui
        ++ lib.optionals (isDarwin && config.my.profiles.core.enableGui) inst.home.darwinGui;
      home = {
        packages = inst.packages ++ [
          inputs.devenv.packages.${pkgs.stdenv.hostPlatform.system}.devenv
        ];
      };
      programs.git.settings.user = {
        name = lib.mkIf (inst.name != null) (lib.mkDefault inst.name);
        email = lib.mkIf (inst.idm.mailAddresses != [ ]) (lib.mkDefault (lib.head inst.idm.mailAddresses));
      };
      # home.stateVersion = config.system.stateVersion;
    }) enabledUsers;
  }
  // lib.optionalAttrs (options ? networking.firewall) {
    networking.firewall = lib.mkIf (hostSyncthingEnabled && activeSyncthingUsers != { }) {
      allowedTCPPorts = lib.mapAttrsToList (
        _: inst: 22000 + inst.syncthing.portOffset
      ) activeSyncthingUsers;
      allowedUDPPorts = lib.concatLists (
        lib.mapAttrsToList (_: inst: [
          (22000 + inst.syncthing.portOffset)
          (21027 + inst.syncthing.portOffset)
        ]) activeSyncthingUsers
      );
    };
  }
  // lib.optionalAttrs (options ? system.primaryUser) {
    system.primaryUser = lib.mkIf (lib.length primaryUserNames == 1) (
      lib.mkDefault (lib.head primaryUserNames)
    );
  };
}
