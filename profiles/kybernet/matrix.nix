{ config, lib, ... }:
let
  profileCfg = config.my.profiles.kybernet;
  serviceCfg = config.services.matrix-continuwuity.settings;
  domain = "matrix.${profileCfg.baseDomain}";
in
{
  sops.secrets = {
    "kanidm/continuwuity-basic-secret" = {
      owner = "kanidm";
      group = "kanidm";
    };
  };

  services = {
    matrix-continuwuity = {
      enable = true;

      settings = {
        global = {
          server_name = profileCfg.baseDomain;

          well_known = {
            client = "https://${domain}";
            server = "${domain}:443";
          };

          oauth.oidc = {
            # TODO: declare IDM base url in module then use here
            discovery_url = "https://idm.narobin.com/oauth2/openid/continuwuity";
            client_id = "continuwuity";
            client_secret_file = "/run/credentials/continuwuity.service/oidc_secret";
          };
        };
      };
    };

    kanidm.provision = {
      groups = {
        "matrix_users" = { };
      };

      systems.oauth2."continuwuity" = {
        displayName = "Continuwuity";
        originLanding = "https://${domain}";
        originUrl = [
          "https://${domain}/_continuwuity/oidc/complete"
        ];
        basicSecretFile = config.sops.secrets."kanidm/continuwuity-basic-secret".path;
        scopeMaps."matrix_users" = [
          "openid"
          "profile"
          "offline_access"
        ];
      };
    };

    cloudflared.tunnels.${profileCfg.cloudflareTunnelId}.ingress =
      let
        matrixPort = lib.toString (lib.head serviceCfg.global.port);
      in
      {
        ${domain} = "http://127.0.0.1:${matrixPort}";
        ${profileCfg.baseDomain} = {
          path = "^/\\.well-known/matrix/.*";
          service = "http://127.0.0.1:${matrixPort}";
        };
      };
  };

  systemd.services.continuwuity.serviceConfig.LoadCredential = [
    "oidc_secret:${config.sops.secrets."kanidm/continuwuity-basic-secret".path}"
  ];
}
