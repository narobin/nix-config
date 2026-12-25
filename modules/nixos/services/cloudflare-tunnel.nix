{ config, lib, ... }:
let
  cfg = config.my.services.cloudflareTunnels;
in
{
  options.my.services.cloudflareTunnels = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.submodule (
        { name, ... }:
        {
          options = {
            tunnelName = lib.mkOption {
              type = lib.types.str;
              default = name;
              description = "Cloudflared tunnel name/ID key under services.cloudflared.tunnels";
            };

            secretPrefix = lib.mkOption {
              type = lib.types.str;
              default = "cloudflare/${name}";
              description = "sops secret prefix containing account-tag, tunnel-secret, and optionally tunnel-id";
            };

            tunnelId = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Static tunnel ID; when null, read from <secretPrefix>/tunnel-id";
            };

            certificateSecret = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Optional sops secret key for the Cloudflare origin certificate (only needed to create/manage routes)";
            };

            default = lib.mkOption {
              type = lib.types.str;
              default = "http_status:404";
            };

            ingress = lib.mkOption {
              type = lib.types.attrsOf lib.types.anything;
              default = { };
            };

            originRequest = lib.mkOption {
              type = lib.types.attrsOf lib.types.anything;
              default = { };
            };
          };
        }
      )
    );
    default = { };
    description = "Cloudflare tunnels with sops-templated credentials";
  };

  config = lib.mkIf (cfg != { }) {
    sops = {
      secrets = lib.mkMerge (
        lib.mapAttrsToList (
          _: t:
          {
            "${t.secretPrefix}/account-tag" = { };
            "${t.secretPrefix}/tunnel-secret" = { };
          }
          // lib.optionalAttrs (t.certificateSecret != null) {
            ${t.certificateSecret} = { };
          }
          // lib.optionalAttrs (t.tunnelId == null) {
            "${t.secretPrefix}/tunnel-id" = { };
          }
        ) cfg
      );

      templates = lib.mapAttrs' (
        name: t:
        lib.nameValuePair "${name}-tunnel.json" {
          content = builtins.toJSON {
            AccountTag = config.sops.placeholder."${t.secretPrefix}/account-tag";
            TunnelSecret = config.sops.placeholder."${t.secretPrefix}/tunnel-secret";
            TunnelID =
              if t.tunnelId != null then t.tunnelId else config.sops.placeholder."${t.secretPrefix}/tunnel-id";
          };
        }
      ) cfg;
    };

    services.cloudflared = {
      enable = true;
      tunnels = lib.mapAttrs' (
        name: t:
        lib.nameValuePair t.tunnelName (
          {
            credentialsFile = config.sops.templates."${name}-tunnel.json".path;
            inherit (t) default ingress originRequest;
          }
          // lib.optionalAttrs (t.certificateSecret != null) {
            certificateFile = config.sops.secrets.${t.certificateSecret}.path;
          }
        )
      ) cfg;
    };
  };
}
