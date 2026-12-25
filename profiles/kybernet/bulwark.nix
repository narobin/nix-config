{ config, ... }:
let
  profileCfg = config.my.profiles.kybernet;
  bulwarkDomain = "webmail.internal";
  bulwarkURL = "https://${bulwarkDomain}";
  stalwartURL = "https://mail.internal";
  port = 8082;
  # Reuse Stalwart's Kanidm client so issuer and JWKS match Directory.objects.kanidm.
  oauthClientId = "stalwart-webui";
  oauthRedirectURLs = [
    "${bulwarkURL}/en/auth/callback"
  ];
  secretTemplate = {
    sopsFile = ./secrets.yaml;
  };
in
{
  sops.secrets = {
    "bulwark/session-secret" = secretTemplate;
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
          issuerUrl = "https://idm.narobin.com/oauth2/openid/${oauthClientId}";
          clientId = oauthClientId;
          extraScopes = "urn:stalwart:oauth:scope:full";
        };
      };
    };

    stalwart.provision.singletons.Http.usePermissiveCors = true;

    kanidm.provision.systems.oauth2.${oauthClientId}.originUrl = oauthRedirectURLs;

    blocky.settings.customDNS.mapping.${bulwarkDomain} =
      builtins.concatStringsSep "," profileCfg.tailscaleIPs;

    nginx.virtualHosts.${bulwarkDomain} = {
      enableACME = true;
      forceSSL = true;
      locations."/" = {
        proxyPass = "http://localhost:${toString port}";
        proxyWebsockets = true;
        extraConfig = ''
          # Required for JMAP EventSource (SSE) push notifications.
          proxy_buffering off;
        '';
      };
    };
  };

  systemd.services = {
    "acme-${bulwarkDomain}" = {
      after = [ "step-ca.service" ];
      wants = [ "step-ca.service" ];
    };

    bulwark = {
      after = [
        "stalwart.service"
        "nginx.service"
      ];
      wants = [ "stalwart.service" ];
      environment.NODE_EXTRA_CA_CERTS = "${../../certs/root_ca.crt}";
    };
  };
}
