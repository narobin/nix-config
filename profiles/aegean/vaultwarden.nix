{ config, ... }:
let
  cfg = config.my.profiles.aegean;
  srvCfg = config.services.vaultwarden;
  domain = "vault.${cfg.baseDomain}";
  inherit (cfg) idmDomain;
in
{
  sops = {
    secrets = {
      "kanidm/vaultwarden-basic-secret" = {
        owner = "kanidm";
        group = "kanidm";
      };
    };
    templates."vaultwarden.env" = {
      owner = "vaultwarden";
      group = "vaultwarden";

      content = ''
        SSO_CLIENT_SECRET=${config.sops.placeholder."kanidm/vaultwarden-basic-secret"}
      '';
    };
  };

  my.services.tailscale-butler.services.vault.https = srvCfg.config.ROCKET_PORT;

  services = {
    vaultwarden = {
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
        SSO_AUTHORITY = "https://${idmDomain}/oauth2/openid/vaultwarden";
        SSO_CLIENT_ID = "vaultwarden";
        SSO_AUTH_ONLY_NOT_SESSION = true;
      };
      environmentFile = config.sops.templates."vaultwarden.env".path;
    };

    kanidm.provision = {
      groups = {
        "vaultwarden_users" = { };
      };

      systems.oauth2."vaultwarden" = {
        displayName = "vaultwarden";
        preferShortUsername = true;
        originLanding = "https://${domain}";
        originUrl = [
          "https://${domain}/identity/connect/oidc-signin"
        ];
        basicSecretFile = config.sops.secrets."kanidm/vaultwarden-basic-secret".path;
        scopeMaps."vaultwarden_users" = [
          "openid"
          "email"
          "profile"
        ];
      };
    };
  };
}
