{ config, pkgs, ... }:
let
  cfg = config.my.profiles.aegean;
in
{
  sops = {
    secrets = {
      "cloudflare/kanidm/account-tag" = { };
      "cloudflare/kanidm/tunnel-secret" = { };
      "cloudflare/kanidm/tunnel-id" = { };
      "cloudflare/tunnel-cert" = { };
      "cloudflare/kanidm/certificate" = {
        owner = "kanidm";
        group = "kanidm";
      };
      "cloudflare/kanidm/private-key" = {
        owner = "kanidm";
        group = "kanidm";
      };
      "kanidm/admin-password" = {
        owner = "kanidm";
        group = "kanidm";
      };
      "kanidm/idm-admin-password" = {
        owner = "kanidm";
        group = "kanidm";
      };
      "kanidm/tailscale-basic-secret" = {
        owner = "kanidm";
        group = "kanidm";
      };
    };

    templates."kanidm-tunnel.json" = {
      content = builtins.toJSON {
        AccountTag = config.sops.placeholder."cloudflare/kanidm/account-tag";
        TunnelSecret = config.sops.placeholder."cloudflare/kanidm/tunnel-secret";
        TunnelID = config.sops.placeholder."cloudflare/kanidm/tunnel-id";
      };
    };
  };

  services = {
    cloudflared = {
      enable = true;
      tunnels."kanidm" = {
        certificateFile = config.sops.secrets."cloudflare/tunnel-cert".path;
        credentialsFile = config.sops.templates."kanidm-tunnel.json".path;
        default = "http_status:404";
        ingress = {
          ${cfg.idmDomain} = "https://127.0.0.1:8443";
        };
        originRequest = {
          noTLSVerify = true;
        };
      };
    };

    kanidm = {
      package = pkgs.kanidmWithSecretProvisioning_1_12;

      server = {
        enable = true;
        settings = {
          bindaddress = "127.0.0.1:8443";
          domain = cfg.idmRoot;
          origin = "https://${cfg.idmDomain}";
          tls_chain = config.sops.secrets."cloudflare/kanidm/certificate".path;
          tls_key = config.sops.secrets."cloudflare/kanidm/private-key".path;
        };
      };

      provision = {
        enable = true;

        adminPasswordFile = config.sops.secrets."kanidm/admin-password".path;
        idmAdminPasswordFile = config.sops.secrets."kanidm/idm-admin-password".path;

        groups = {
          "tailnet_users" = { };
          "idm_people_on_boarding" = { };
        };

        # TODO: derive user definitions from custom users module
        persons = {
          "cabine" = {
            displayName = "Zach Rice";
            mailAddresses = [ "zacharydavidrice@gmail.com" ];
            groups = [
              "tailnet_users"
              "immich_users"
              "forgejo_users"
              "vaultwarden_users"
              "miniflux_users"
              "matrix_users"
            ];
          };
          "noah" = {
            displayName = "Noah Robinson";
            mailAddresses = [ "noah@narobin.com" ];
            groups = [
              "tailnet_users"
              "idm_people_on_boarding"
              "immich_admins"
              "forgejo_admins"
              "vaultwarden_users"
              "miniflux_users"
              "matrix_users"
            ];
          };
        };

        systems.oauth2 = {
          "tailscale" = {
            displayName = "Tailscale";
            originUrl = "https://login.tailscale.com/a/oauth_response";
            originLanding = "https://login.tailscale.com/";
            basicSecretFile = config.sops.secrets."kanidm/tailscale-basic-secret".path;
            scopeMaps."tailnet_users" = [
              "openid"
              "email"
              "profile"
            ];
          };
        };
      };
    };
  };
}
