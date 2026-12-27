{ config, ... }:
let
  inherit (config.my) hostName;
  tailscaleKeyName = "${hostName}/tailscale-auth-key";
in
{
  assertions = [
    {
      assertion = hostName != null;
      message = "relay tailscale configuration requires my.hostName to be set";
    }
  ];

  sops.secrets.${tailscaleKeyName} = {
    sopsFile = ./secrets.yaml;
  };

  my.services.tailscale = {
    enable = true;
    authKeyFile = config.sops.secrets.${tailscaleKeyName}.path;
  };
}
