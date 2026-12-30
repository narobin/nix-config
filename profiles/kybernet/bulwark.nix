{ config, ... }:
let
  profileCfg = config.my.profiles.kybernet;
  bulwarkDomain = "webmail.${profileCfg.baseDomain}";
  bulwarkURL = "https://${bulwarkDomain}";
  stalwartURL = "https://mail.${profileCfg.baseDomain}";
  port = 8082;
  # Reuse Stalwart's Kanidm client so issuer and JWKS match Directory.objects.kanidm.
  oauthClientId = "stalwart-webui";
  oauth = config.my.idm.oauthClients.${oauthClientId};
  oauthRedirectURLs = [
    "${bulwarkURL}/en/auth/callback"
  ];
  secretTemplate = {
    sopsFile = ./secrets.yaml;
  };
  localURL = "http://localhost:${toString port}";
in
{
  sops.secrets = {
    "bulwark/session-secret" = secretTemplate;
  };

  my = {
    idm.oauthClients.${oauthClientId}.originUrl = oauthRedirectURLs;

    services = {
      internalVhosts.${bulwarkDomain}.vhost.locations."/" = {
        proxyPass = localURL;
        proxyWebsockets = true;
        extraConfig = ''
          # Required for JMAP EventSource (SSE) push notifications.
          proxy_buffering off;
        '';
      };
      cloudflareTunnels.kybernet.ingress = {
        ${bulwarkDomain} = localURL;
      };
    };
  };

  services = {
    bulwark = {
      enable = true;
      # Avoid Next.js 16 rewriting [::1] to localhost and self-proxying over HTTPS (#1487).
      hostname = "localhost";
      inherit port;
      settings = {
        jmapServerUrl = stalwartURL;
        settingsSyncEnabled = true;
        sessionSecretFile = config.sops.secrets."bulwark/session-secret".path;
        stalwartFeaturesEnabled = true;
        stalwartAdminAccess = "auto";
        oauth = {
          enabled = true;
          only = true;
          inherit (oauth) issuerUrl;
          clientId = oauthClientId;
          extraScopes = "urn:stalwart:oauth:scope:full";
        };
      };
    };

    stalwart.provision.singletons.Http.usePermissiveCors = true;
  };

  systemd.services.bulwark = {
    after = [
      "stalwart.service"
      "nginx.service"
    ];
    wants = [ "stalwart.service" ];
    environment.NODE_EXTRA_CA_CERTS = "${../../certs/root_ca.crt}";
  };
}
