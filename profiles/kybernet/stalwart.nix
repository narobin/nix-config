{ pkgs, config, ... }:
let
  cfg = config.my.profiles.kybernet;
  mailURL = "https://mail.${cfg.baseDomain}";
in
{
  sops.secrets = {
    "stalwart/admin-password" = {
      sopsFile = ./secrets.yaml;
      user = "stalwart";
    };
    "stalwart/garage-env" = {
      sopsFile = ./secrets.yaml;
    };
  };

  services = {
    stalwart = {
      enable = true;
      package = pkgs.stalwart_1;
      url = mailURL;
      admin = {
        enable = true;
        username = "admin";
      };
      credentials = {
        admin = config.sops.secrets."stalwart/admin-password".path;
      };
      stateVersion = "26.11";
      settings = {
        "@type" = "FoundationDb";
      };
      provision = {
        enable = true;

        objects = {
          Domain.objects.primary = {
            name = "kyber.land";
          };

          Directory.objects.kanidm = {
            "@type" = "oidc";
            description = "Kanidm OIDC";
            issuerUrl = "https://idm.narobin.com/oauth2/openid/stalwart-webui";
            acceptedAudiences = {
              "stalwart-webui" = true;
            };
            claimUsername = "preferred_username";
            usernameDomain = "kyber.land";
            claimName = "name";
            claimGroups = "groups";
            unscopedTokens = "interoperableServices";
          };

          # TODO: create users from users module?
          # Account.objects = {};
        };

        singletons = {
          Authentication = {
            directoryId = "#kanidm";
          };
          BlobStore = {
            "@type" = "s3";
            bucket = "stalwart";
            region = {
              "@type" = "Custom";
              url = "http://127.0.0.1:3901";
              region = "homelab";
            };
            accessKeyId = {
              "@type" = "EnvironmentVariable";
              variableName = "GARAGE_ACCESS_KEY_ID";
            };
            secretKey = {
              "@type" = "EnvironmentVariable";
              variableName = "GARAGE_SECRET_ACCESS_KEY";
            };
            sessionToken = {
              "@type" = "None";
            };
            verifyAfterWrite = true;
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

      systems.oauth2."stalwart" = {
        public = true;
        displayName = "Stalwart";
        originLanding = mailURL;
        originUrl = [
          "${mailURL}/account/oauth/callback"
        ];
        preferShortUsername = true;
        scopeMaps."stalwart_users" = [
          "openid"
          "email"
          "profile"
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
  };

  systemd.services.stalwart = {
    after = [
      "tailscaled.service"
      "foundationdb.service"
      "garage.service"
    ];
    wants = [
      "foundationdb.service"
      "garage.service"
    ];
    serviceConfig.EnvironmentFile = [
      config.sops.secrets."stalwart/garage-env".path
    ];
  };
}
