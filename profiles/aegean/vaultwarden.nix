{ config, ... }:
let
  cfg = config.my.profiles.aegean;
  oauth = config.my.idm.oauthClients.vaultwarden;
  srvCfg = config.services.vaultwarden;
  domain = "vault.${cfg.baseDomain}";
in
{
  sops.templates."vaultwarden.env" = {
    owner = "vaultwarden";
    group = "vaultwarden";

    content = ''
      SSO_CLIENT_SECRET=${config.sops.placeholder.${oauth.secretName}}
    '';
  };

  my = {
    services.tailscale-butler.services.vault.https = srvCfg.config.ROCKET_PORT;

    idm.oauthClients.vaultwarden = {
      displayName = "vaultwarden";
      preferShortUsername = true;
      originLanding = "https://${domain}";
      originUrl = [
        "https://${domain}/identity/connect/oidc-signin"
      ];
      groups."vaultwarden_users" = { };
      scopeMaps."vaultwarden_users" = [
        "openid"
        "email"
        "profile"
      ];
    };
  };

  services.vaultwarden = {
    enable = true;

    config = {
      # Hosting
      DOMAIN = "https://${domain}";
      ROCKET_ADDRESS = "127.0.0.1";
      ROCKET_PORT = 8000;

      # Data
      TRASH_AUTO_DELETE_DAYS = 30;

      # Auth
      SSO_ENABLED = true;
      SSO_ONLY = true;
      SSO_AUTHORITY = oauth.issuerUrl;
      SSO_CLIENT_ID = "vaultwarden";
      SSO_AUTH_ONLY_NOT_SESSION = true;
    };
    environmentFile = config.sops.templates."vaultwarden.env".path;
  };
}
