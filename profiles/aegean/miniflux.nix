{ config, ... }:
let
  cfg = config.my.profiles.aegean;
  hostname = "miniflux.${cfg.baseDomain}";
  port = 8080;
in
{
  sops = {
    secrets = {
      "miniflux/admin-username" = { };
      "miniflux/admin-password" = { };
      "kanidm/miniflux-basic-secret" = {
        owner = "kanidm";
        group = "kanidm";
      };
    };

    templates."miniflux.env" = {
      content = ''
        ADMIN_USERNAME=${config.sops.placeholder."miniflux/admin-username"}
        ADMIN_PASSWORD=${config.sops.placeholder."miniflux/admin-password"}
        OAUTH2_CLIENT_SECRET=${config.sops.placeholder."kanidm/miniflux-basic-secret"}
      '';
    };
  };

  my.services.tailscale-butler.services.miniflux.https = port;

  services = {
    miniflux = {
      enable = true;

      config = {
        LISTEN_ADDR = "127.0.0.1:${toString port}";
        DISABLE_LOCAL_AUTH = 1;
        OAUTH2_PROVIDER = "oidc";
        OAUTH2_CLIENT_ID = "miniflux";
        OAUTH2_REDIRECT_URL = "https://${hostname}/oauth2/oidc/callback";
        OAUTH2_OIDC_DISCOVERY_ENDPOINT = "https://${cfg.idmDomain}/oauth2/openid/miniflux";
        OAUTH2_USER_CREATION = 1;
      };

      adminCredentialsFile = config.sops.templates."miniflux.env".path;
    };

    kanidm.provision = {
      groups = {
        "miniflux_users" = { };
      };

      systems.oauth2."miniflux" = {
        displayName = "Miniflux";
        originLanding = "https://${hostname}";
        originUrl = [
          "https://${hostname}/oauth2/oidc/callback"
        ];
        basicSecretFile = config.sops.secrets."kanidm/miniflux-basic-secret".path;
        scopeMaps."miniflux_users" = [
          "openid"
          "email"
          "profile"
        ];
      };
    };
  };
}
