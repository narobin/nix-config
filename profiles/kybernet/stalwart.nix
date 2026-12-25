{ pkgs, config, ... }:
let
  profileCfg = config.my.profiles.kybernet;
  # cfg = config.my.profiles.kybernet;
  # mailURL = "https://mail.${cfg.baseDomain}";
  mailURL = "https://mail.aegean-penny.ts.net";
  stalwartDomain = "mail.internal";
  ports = {
    management = 8081;
    smtp = 10025;
    smtps = 10465;
    imap = 993;
    submissions = 465;
  };
  portsList = builtins.attrValues ports;
  oauthRedirectURLs = [
    "${mailURL}/account/oauth/callback"
    "${mailURL}/admin/oauth/callback"
  ];
  oauthClientId = "stalwart-webui";
  cred = c: "/run/credentials/stalwart.service/${c}";
  secretTemplate = {
    sopsFile = ./secrets.yaml;
  };
in
{
  sops.secrets = {
    "stalwart/admin-password" = secretTemplate;
    "stalwart/garage-key-id" = secretTemplate;
    "stalwart/garage-secret" = secretTemplate;
    "stalwart/cloudflare-token" = secretTemplate;
    "stalwart/purelymail-password" = secretTemplate;
    "stalwart/tailscale-cert/cert" = secretTemplate;
    "stalwart/tailscale-cert/key" = secretTemplate;
  };

  my.services.tailscale-butler.services.mail.https = ports.management;

  security.acme.certs."mail.internal" = {
    group = "acme";
    reloadServices = [ "stalwart.service" ];
  };
  users.users.nginx.extraGroups = [ "acme" ];

  services = {
    stalwart = {
      enable = true;
      package = pkgs.stalwart_1;
      url = mailURL;
      recovery = {
        enable = false;
        port = 8081;
      };
      admin = {
        enable = true;
        username = "admin";
      };
      credentials = {
        admin = config.sops.secrets."stalwart/admin-password".path;
        garage-key-id = config.sops.secrets."stalwart/garage-key-id".path;
        garage-secret = config.sops.secrets."stalwart/garage-secret".path;
        cloudflare-token = config.sops.secrets."stalwart/cloudflare-token".path;
        purelymail-password = config.sops.secrets."stalwart/purelymail-password".path;
        tailscale-cert-key = config.sops.secrets."stalwart/tailscale-cert/key".path;
        tailscale-cert = config.sops.secrets."stalwart/tailscale-cert/cert".path;
      };
      stateVersion = "26.11";
      settings = {
        "@type" = "FoundationDb";
      };
      provision = {
        enable = true;
        urls = [ "http://[::1]:${toString ports.management}" ];

        objects = {
          NetworkListener = {
            reconcile = true;
            match = [ "name" ];
            objects = {
              listener-mgmt = {
                name = "management";
                protocol = "http";
                bind = [
                  "[::1]:${toString ports.management}"
                ];
                useTls = false;
              };
              listener-smtp = {
                name = "smtp";
                protocol = "smtp";
                bind = [
                  "[::]:${toString ports.smtp}"
                ];
              };
              listener-smtps = {
                name = "smtps";
                protocol = "smtp";
                bind = [
                  "[::]:${toString ports.smtps}"
                ];
                implicitTls = true;
              };
              listener-imap = {
                name = "imap";
                protocol = "imap";
                bind = [
                  "[::]:${toString ports.imap}"
                ];
                useTls = true;
                implicitTls = true;
              };
              listener-submissions = {
                name = "submissions";
                protocol = "smtp";
                bind = [ "[::]:${toString ports.submissions}" ];
                useTls = true;
                implicitTls = true;
              };
            };
          };

          DnsServer = {
            reconcile = true;
            objects.cloudflare = {
              "@type" = "Cloudflare";
              description = "Cloudflare DNS";
              secret = {
                "@type" = "File";
                filePath = cred "cloudflare-token";
              };
            };
          };

          Domain = {
            reconcile = true;
            objects = {
              primary = {
                name = "kyber.land";
                dnsManagement = {
                  "@type" = "Automatic";
                  dnsServerId = "#cloudflare";
                  publishRecords = [
                    "autoConfig"
                    "autoConfigLegacy"
                    "autoDiscover"
                    "caa"
                    "dkim"
                    "dmarc"
                    "mtaSts"
                    "mx"
                    "srv"
                    "tlsRpt"
                  ];
                };
              };
            };
          };

          MtaRoute.objects.purelymail = {
            "@type" = "Relay";
            name = "purelymail";
            description = "Purelymail Relay";
            host = "smtp.purelymail.com";
            port = 465;
            protocol = "smtp";
            implicitTls = true;
            auth = {
              "@type" = "Basic";
              username = "kyberland@purelymail.com";
              secret = {
                "@type" = "File";
                filePath = cred "purelymail-password";
              };
            };
          };

          Directory.objects.kanidm = {
            "@type" = "Oidc";
            description = "Kanidm OIDC";
            issuerUrl = "https://idm.narobin.com/oauth2/openid/${oauthClientId}";
            acceptedAudiences = [
              oauthClientId
            ];
            claimUsername = "preferred_username";
            usernameDomain = "kyber.land";
            claimName = "name";
            claimGroups = "stalwart_groups";
            unscopedTokens = "interoperable";
          };

          OAuthClient.objects.${oauthClientId} = {
            clientId = oauthClientId;
            description = "Stalwart WebUI";
            redirectUris = oauthRedirectURLs;
            scopes = [ "full" ];
          };

          Application = {
            match = [ "description" ];
            objects.webui = {
              description = "Stalwart Web Interface";
              inherit oauthClientId;
              oauthScopes = [
                "openid"
                "email"
                "profile"
                "urn:stalwart:oauth:scope:full"
              ];
            };
          };

          # TODO: create users from users module
          # Account.objects = {};
        };

        singletons = {
          SystemSettings = {
            defaultHostname = "mail.kyber.land";
            defaultDomainId = "#primary";
            proxyTrustedNetworks = [
              "100.115.208.42"
              "fd7a:115c:a1e0::ff30:d02b"
            ];
          };
          Authentication = {
            directoryId = "#kanidm";
          };
          BlobStore = {
            "@type" = "S3";
            bucket = "stalwart";
            region = {
              "@type" = "Custom";
              url = "http://127.0.0.1:3900";
              region = "homelab";
            };
            accessKeyId = {
              "@type" = "File";
              filePath = cred "garage-key-id";
            };
            secretKey = {
              "@type" = "File";
              filePath = cred "garage-secret";
            };
            sessionToken = {
              "@type" = "None";
            };
            verifyAfterWrite = true;
          };
          MtaOutboundStrategy = {
            route = {
              match = [
                {
                  "if" = "is_local_domain(rcpt_domain)";
                  "then" = "'local'";
                }
              ];
              "else" = "'purelymail'";
            };
          };
        };
      };
    };

    kanidm.provision = {
      groups = {
        stalwart_users = { };
        stalwart_family = { };
        stalwart_ops = { };
        stalwart_kybermen = { };
      };

      systems.oauth2.${oauthClientId} = {
        public = true;
        displayName = "Stalwart WebUI";
        originLanding = mailURL;
        originUrl = oauthRedirectURLs;

        preferShortUsername = true;
        scopeMaps."stalwart_users" = [
          "openid"
          "email"
          "profile"
          "urn:stalwart:oauth:scope:full"
        ];
        claimMaps.stalwart_groups = {
          joinType = "array";
          valuesByGroup = {
            stalwart_family = [ "family" ];
            stalwart_ops = [ "ops" ];
            stalwart_kybermen = [ "kybermen" ];
          };
        };
      };
    };

    blocky.settings.customDNS.mapping.${stalwartDomain} =
      builtins.concatStringsSep "," profileCfg.tailscaleIPs;

    nginx.virtualHosts."mail.internal" = {
      enableACME = true;
      forceSSL = true;
      locations."/" = {
        proxyPass = "http://[::1]:${toString ports.management}";
        proxyWebsockets = true;
      };
    };
  };

  systemd = {
    services.stalwart = {
      after = [
        "tailscaled.service"
        "foundationdb.service"
        "garage.service"
      ];
      wants = [
        "foundationdb.service"
        "garage.service"
      ];
      serviceConfig = {
        LogsDirectory = "stalwart";
        LogsDirectoryMode = "0750";
        SupplementaryGroups = [ "acme" ];
      };
    };
    tmpfiles.rules = [
      "d '/var/log/stalwart' 0750 '${config.services.stalwart.user}' '${config.services.stalwart.group}' 14d -"
    ];
  };

  networking.firewall.interfaces."tailscale0".allowedTCPPorts = portsList;
}
