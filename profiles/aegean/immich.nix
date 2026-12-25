{ config, ... }:
let
  cfg = config.my.profiles.aegean;
  oauth = config.my.idm.oauthClients.immich;
  srvCfg = config.services.immich;
  hostname = "capture.${cfg.baseDomain}";
in
{
  my = {
    services.tailscale-butler.services.capture.https = srvCfg.port;

    idm.oauthClients.immich = {
      displayName = "Immich";
      originLanding = "https://${hostname}";
      originUrl = [
        "https://${hostname}/auth/login"
        "https://${hostname}/user-settings"
        "app.immich:///oauth-callback"
      ];
      groups = {
        "immich_users".members = [ "immich_admins" ];
        "immich_admins" = { };
      };
      scopeMaps."immich_users" = [
        "openid"
        "email"
        "profile"
      ];
      claimMaps = {
        "immich_role" = {
          joinType = "csv";
          valuesByGroup = {
            "immich_admins" = [ "admin" ];
          };
        };
        "immich_quota" = {
          joinType = "csv";
          valuesByGroup = {
            "immich_admins" = [ "0" ];
            "immich_users" = [ "100" ];
          };
        };
      };
    };
  };

  systemd.services.immich-server.serviceConfig.LoadCredential = [
    "immich-oidc-secret:${oauth.secretFile}"
  ];

  services.immich = {
    enable = true;
    settings = {
      oauth = {
        enabled = true;
        autoLaunch = true;
        autoRegister = true;
        clientId = "immich";
        clientSecret._secret = "/run/credentials/immich-server.service/immich-oidc-secret";
        inherit (oauth) issuerUrl;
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
}
