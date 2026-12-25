{
  config,
  lib,
  ...
}:
let
  cfg = config.my.profiles.aegean;
  secrets = config.sops.secrets;
  srvCfg = config.services.forgejo;
  hostname = "forge.${cfg.baseDomain}";
in
{
  sops.secrets = {
    "kanidm/forgejo-basic-secret" = {
      owner = "kanidm";
      group = "kanidm";
    };
  };

  my.services.tailscale-butler.services.forge = {
    https = srvCfg.settings.server.HTTP_PORT;
    tcp = srvCfg.settings.server.SSH_PORT;
  };

  services = {
    forgejo = {
      enable = true;
      stateDir = "/srv/forgejo";
      lfs.enable = true;
      settings = {
        server = {
          DOMAIN = hostname;
          ROOT_URL = "https://${srvCfg.settings.server.DOMAIN}/";
          HTTP_PORT = 3000;
          SSH_PORT = lib.head config.services.openssh.ports;
          START_SSH_SERVER = false;
        };
        repository = {
          DISABLE_HTTP_GIT = true;
        };
        service = {
          DISABLE_REGISTRATION = true;
          ALLOW_ONLY_EXTERNAL_REGISTRATION = true;
          ENABLE_INTERNAL_SIGNIN = false;
          ENABLE_BASIC_AUTHENTICATION = false;
        };
        oauth2_client = {
          ENABLE_AUTO_REGISTRATION = true;
        };
      };
    };

    openssh = {
      settings.AllowUsers = [ srvCfg.user ];
      extraConfig = ''
        Match User ${srvCfg.user}
          DisableForwarding yes
          PermitTTY no
      '';
    };

    # TODO: set up runners
    forgejo-runner = { };

    kanidm.provision = {
      groups = {
        "forgejo_users" = {
          members = [ "forgejo_admins" ];
        };
        "forgejo_admins" = { };
      };

      systems.oauth2."forgejo" = {
        displayName = "Forgejo";
        preferShortUsername = true;
        originLanding = "https://${hostname}";
        originUrl = [
          "https://${hostname}/user/oauth2/Kanidm/callback"
        ];
        basicSecretFile = secrets."kanidm/forgejo-basic-secret".path;
        scopeMaps."forgejo_users" = [
          "openid"
          "email"
          "profile"
          "ssh_publickeys"
        ];
        claimMaps."forgejo_role" = {
          joinType = "csv";
          valuesByGroup = {
            "forgejo_admins" = [ "admin" ];
          };
        };
      };
    };
  };
}
