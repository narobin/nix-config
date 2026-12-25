{ config, lib, ... }:
let
  profileCfg = config.my.profiles.kybernet;
  oauth = config.my.idm.oauthClients.continuwuity;
  serviceCfg = config.services.matrix-continuwuity.settings;
  domain = "matrix.${profileCfg.baseDomain}";
  matrixPort = lib.toString (lib.head serviceCfg.global.port);
in
{
  my = {
    idm.oauthClients.continuwuity = {
      displayName = "Continuwuity";
      originLanding = "https://${domain}";
      originUrl = [
        "https://${domain}/_continuwuity/oidc/complete"
      ];
      groups."matrix_users" = { };
      scopeMaps."matrix_users" = [
        "openid"
        "profile"
        "offline_access"
      ];
    };

    services.cloudflareTunnels.kybernet.ingress = {
      ${domain} = "http://127.0.0.1:${matrixPort}";
      ${profileCfg.baseDomain} = {
        path = "^/\\.well-known/matrix/.*";
        service = "http://127.0.0.1:${matrixPort}";
      };
    };
  };

  systemd.services.matrix-continuwuity.serviceConfig.LoadCredential = [
    "continuwuity-oidc-secret:${oauth.secretFile}"
  ];

  services.matrix-continuwuity = {
    enable = true;

    settings = {
      global = {
        server_name = profileCfg.baseDomain;

        well_known = {
          client = "https://${domain}";
          server = "${domain}:443";
        };

        oauth.oidc = {
          discovery_url = oauth.issuerUrl;
          client_id = "continuwuity";
          client_secret_file = "/run/credentials/matrix-continuwuity.service/continuwuity-oidc-secret";
        };
      };
    };
  };
}
