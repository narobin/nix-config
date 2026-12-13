{ config, ... }:
{
  sops.secrets."vrrr/tailscale-key" = {
    sopsFile = ../../../secrets/vrrr.yaml;
  };

  networking.firewall = {
    trustedInterfaces = [ config.services.tailscale.interfaceName ];
    allowedUDPPorts = [ config.services.tailscale.port ];
  };

  systemd.services.tailscaled.serviceConfig.Environment = [
    "TS_DEBUG_FIREWALL_MODE=nftables"
  ];

  services.tailscale = {
    enable = true;
    # TODO: make this key file handling more generic
    authKeyFile = config.sops.secrets."vrrr/tailscale-key".path;
    port = 30002;
  };

  my.services.tailscale-butler.enable = true;
}
