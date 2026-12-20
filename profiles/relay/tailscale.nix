{ config, ... }:
let
  cfg = config.services.tailscale;
in
{
  sops.secrets."astropath/tailscale-auth-key" = {
    sopsFile = ./secrets.yaml;
  };

  services.tailscale = {
    enable = true;
    authKeyFile = config.sops.secrets."astropath/tailscale-auth-key".path;
  };

  systemd.services.tailscaled.serviceConfig.Environment = [
    "TS_DEBUG_FIREWALL_MODE=nftables"
  ];

  networking.firewall.interfaces.${cfg.interfaceName} = {
    allowedUDPPorts = [ cfg.port ];
  };
}
