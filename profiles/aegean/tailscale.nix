{ config, ... }:
{
  sops.secrets."vrrr/tailscale-key" = {
    sopsFile = ../../secrets/vrrr.yaml;
  };

  my = {
    services = {
      tailscale = {
        enable = true;
        # TODO: make this key file handling more generic
        authKeyFile = config.sops.secrets."vrrr/tailscale-key".path;
        port = 30002;
      };
      tailscale-butler.enable = true;
    };

    idm.oauthClients.tailscale = {
      displayName = "Tailscale";
      originUrl = "https://login.tailscale.com/a/oauth_response";
      originLanding = "https://login.tailscale.com/";
      groups."tailnet_users" = { };
      scopeMaps."tailnet_users" = [
        "openid"
        "email"
        "profile"
      ];
    };
  };
}
