{ config, ... }:
let
  cfg = config.my.profiles.aegean;
  srvCfg = config.services.immich;
  secrets = config.sops.secrets;
  hostname = "capture.${cfg.baseDomain}";
in
{
  sops = {
    secrets = {
      "kanidm/immich-basic-secret" = {
        owner = "kanidm";
        group = "kanidm";
      };
    };

    templates."immich-oidc-secret" = {
      owner = config.services.immich.user;
      group = config.services.immich.group;
      mode = "0400";
      content = config.sops.placeholder."kanidm/immich-basic-secret";
    };
  };

  my.services.tailscale-butler.services.capture.https = srvCfg.port;

  services = {
    immich = {
      enable = true;
      settings = {
        oauth = {
          enabled = true;
          autoLaunch = true;
          autoRegister = true;
          clientId = "immich";
          clientSecret._secret = config.sops.templates."immich-oidc-secret".path;
          issuerUrl = "https://${cfg.idmDomain}/oauth2/openid/immich";
          signingAlgorithm = "ES256";
          defaultStorageQuota = 30;
          storageQuotaClaim = "immich_quota";
          roleClaim = "immich_role";
        };
        passwordLogin = {
          enabled = false;
        };
      };
    };

    kanidm.provision = {
      groups = {
        "immich_users" = {
          members = [ "immich_admins" ];
        };
        "immich_admins" = { };
      };

      systems.oauth2."immich" = {
        displayName = "Immich";
        originLanding = "https://${hostname}";
        originUrl = [
          "https://${hostname}/auth/login"
          "https://${hostname}/user-settings"
          "app.immich:///oauth-callback"
        ];
        basicSecretFile = secrets."kanidm/immich-basic-secret".path;
        scopeMaps."immich_users" = [
          "openid"
          "email"
          "profile"
        ];
        claimMaps."immich_role" = {
          joinType = "csv";
          valuesByGroup = {
            "immich_admins" = [ "admin" ];
          };
        };
        claimMaps."immich_quota" = {
          joinType = "csv";
          valuesByGroup = {
            "immich_admins" = [ "0" ];
            "immich_users" = [ "100" ];
          };
        };
      };
    };
  };
}
