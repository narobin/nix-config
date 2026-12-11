{ config, lib, ... }:
let
  profileCfg = config.my.profile.kybernet;
  serviceCfg = config.services.matrix-continuwuity.settings;
  domain = "matrix.${profileCfg.baseDomain}";
in
{
  config = lib.mkIf profileCfg.enable {
    assertions = [
      {
        assertion = config.services.kanidm.server.enable && config.services.kanidm.provision.enable;
        message = "kanidm and kanidm provision must be enabled for matrix (continuwuity) to be enabled";
      }
    ];

    sops.secrets = {
      "kanidm/continuwuity-basic-secret" = {
        group = "kanidm";
        mode = "0440";
      };
    };

    services = {
      matrix-continuwuity = {
        enable = true;
        group = "kanidm";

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
              client_secret_file = config.sops.secrets."kanidm/continuwuity-basic-secret".path;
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
  };
}
