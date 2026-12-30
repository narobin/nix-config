{
  pkgs,
  config,
  lib,
  ...
}:
let
  profileCfg = config.my.profiles.kybernet;
  currentHost = config.my.hosts.${config.my.hostName};
  relayHosts = lib.filter (h: lib.elem "relay" h.roles) (lib.attrValues config.my.hosts);
  garageS3 = config.services.garage.settings.s3_api;
  oauth = config.my.idm.oauthClients.${oauthClientId};
  stalwartDomain = "mail.internal";
  stalwartURL = "https://${stalwartDomain}";
  ports = {
    management = 8081;
    smtp = currentHost.ports.stalwartSmtp;
    smtps = currentHost.ports.stalwartSmtps;
    imap = 993;
    imaps = currentHost.ports.stalwartImaps;
    submissions = 465;
    public = currentHost.ports.stalwartHttps;
  };
  oauthRedirectURLs = [
    "${stalwartURL}/account/oauth/callback"
    "${stalwartURL}/admin/oauth/callback"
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
  };

  security.acme.certs."mail.internal" = {
    group = "acme";
    reloadServices = [ "stalwart.service" ];
  };
  users.users.nginx.extraGroups = [ "acme" ];

  services = {
    stalwart = {
      enable = true;
      package = pkgs.stalwart_1;
      url = stalwartURL;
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
              listener-imaps = {
                name = "imaps";
                protocol = "imap";
                bind = [
                  "[::]:${toString ports.imaps}"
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
              listener-public = {
                name = "public";
                protocol = "http";
                bind = [ "[::]:${toString ports.public}" ];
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
                name = profileCfg.baseDomain;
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
            inherit (oauth) issuerUrl;
            acceptedAudiences = [
              oauthClientId
            ];
            claimUsername = "preferred_username";
            usernameDomain = profileCfg.baseDomain;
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
            defaultHostname = "mail.${profileCfg.baseDomain}";
            defaultDomainId = "#primary";
            proxyTrustedNetworks = lib.concatMap (h: h.tailscaleIPs) relayHosts;
          };
          Authentication = {
            directoryId = "#kanidm";
          };
          BlobStore = {
            "@type" = "S3";
            bucket = "stalwart";
            region = {
              "@type" = "Custom";
              url = "http://${garageS3.api_bind_addr}";
              region = garageS3.s3_region;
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
  };

  my = {
    idm.oauthClients.${oauthClientId} = {
      public = true;
      displayName = "Stalwart WebUI";
      originLanding = stalwartURL;
      originUrl = oauthRedirectURLs;

      preferShortUsername = true;
      groups = {
        stalwart_users.members = [ "stalwart_admins" ];
        stalwart_admins = { };
        stalwart_family = { };
        stalwart_ops = { };
        stalwart_kybermen = { };
      };
      scopeMaps."stalwart_users" = [
        "openid"
        "email"
        "profile"
        "urn:stalwart:oauth:scope:full"
      ];
      claimMaps."stalwart_groups" = {
        joinType = "array";
        valuesByGroup = {
          stalwart_admins = [ "admin" ];
          stalwart_family = [ "family" ];
          stalwart_ops = [ "ops" ];
          stalwart_kybermen = [ "kybermen" ];
        };
      };
    };

    services.internalVhosts.${stalwartDomain}.vhost.locations."/" = {
      proxyPass = "http://[::1]:${toString ports.management}";
      proxyWebsockets = true;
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

  networking.firewall.interfaces."tailscale0".allowedTCPPorts = with ports; [
    imap
    imaps
    public
    smtp
    smtps
    submissions
  ];
}
