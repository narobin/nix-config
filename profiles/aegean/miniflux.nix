{ config, ... }:
let
  cfg = config.my.profiles.aegean;
  oauth = config.my.idm.oauthClients.miniflux;
  hostname = "miniflux.${cfg.baseDomain}";
  port = 8080;
in
{
  sops = {
    secrets = {
      "miniflux/admin-username" = { };
      "miniflux/admin-password" = { };
    };

    templates."miniflux.env" = {
      content = ''
        ADMIN_USERNAME=${config.sops.placeholder."miniflux/admin-username"}
        ADMIN_PASSWORD=${config.sops.placeholder."miniflux/admin-password"}
        OAUTH2_CLIENT_SECRET=${config.sops.placeholder.${oauth.secretName}}
      '';
    };
  };

  my = {
    services.tailscale-butler.services.miniflux.https = port;

    idm.oauthClients.miniflux = {
      displayName = "Miniflux";
      originLanding = "https://${hostname}";
      originUrl = [
        "https://${hostname}/oauth2/oidc/callback"
      ];
      groups."miniflux_users" = { };
      scopeMaps."miniflux_users" = [
        "openid"
        "email"
        "profile"
      ];
    };
  };

  services.miniflux = {
    enable = true;

    config = {
      LISTEN_ADDR = "127.0.0.1:${toString port}";
      DISABLE_LOCAL_AUTH = 1;
      OAUTH2_PROVIDER = "oidc";
      OAUTH2_CLIENT_ID = "miniflux";
      OAUTH2_REDIRECT_URL = "https://${hostname}/oauth2/oidc/callback";
      OAUTH2_OIDC_DISCOVERY_ENDPOINT = oauth.issuerUrl;
      OAUTH2_USER_CREATION = 1;
    };

    adminCredentialsFile = config.sops.templates."miniflux.env".path;
  };
}
