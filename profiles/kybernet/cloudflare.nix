{ config, lib, ... }:
let
  profileCfg = config.my.profile.kybernet;
  # domain = "matrix.${profileCfg.baseDomain}";
in
{
  config = lib.mkIf profileCfg.enable {
    assertions = [
      {
        assertion = profileCfg.cloudflareTunnelId != null;
        message = "cloudflare tunnel ID must be set when the kybernet profile is enabled";
      }
    ];

    sops = {
      secrets = {
        "cloudflare/kybernet/account-tag" = { };
        "cloudflare/kybernet/tunnel-secret" = { };
        "cloudflare/kybernet/tunnel-id" = { };

      };

      templates."kybernet-tunnel.json" = {
        content = ''
          {
            "AccountTag": "${config.sops.placeholder."cloudflare/kybernet/account-tag"}",
            "TunnelSecret": "${config.sops.placeholder."cloudflare/kybernet/tunnel-secret"}",
            "TunnelID": "${config.sops.placeholder."cloudflare/kybernet/tunnel-id"}"
          }
        '';
      };
    };

    services.cloudflared.tunnels.${profileCfg.cloudflareTunnelId} = {
      # certificateFile = config.sops.secrets."cloudflare/tunnel-cert".path;
      credentialsFile = config.sops.templates."kybernet-tunnel.json".path;
      default = "http_status:404";
    };
  };
}
