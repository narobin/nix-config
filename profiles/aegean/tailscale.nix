{ config, ... }:
let
  inherit (config.my) hostName;
  tailscaleKeyName = "${hostName}/tailscale-key";
in
{
  assertions = [
    {
      assertion = hostName != null;
      message = "aegean tailscale configuration requires my.hostName to be set";
    }
  ];

  sops.secrets.${tailscaleKeyName} = {
    sopsFile = ../../secrets + "/${hostName}.yaml";
  };

  my = {
    services = {
      tailscale = {
        enable = true;
        # TODO: make this key file handling more generic
        authKeyFile = config.sops.secrets.${tailscaleKeyName}.path;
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
