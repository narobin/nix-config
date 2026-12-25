{ config, lib, ... }:
let
  cfg = config.my.services.tailscale;
  tsCfg = config.services.tailscale;
in
{
  options.my.services.tailscale = {
    enable = lib.mkEnableOption "Tailscale client daemon with firewall and nftables wiring";

    authKeyFile = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Path to a Tailscale auth key file for unattended login";
    };

    port = lib.mkOption {
      type = lib.types.nullOr lib.types.port;
      default = null;
      description = "Optional UDP listen port override for tailscaled";
    };

    useNftables = lib.mkOption {
      type = lib.types.bool;
      default = config.networking.nftables.enable;
      description = "Set TS_DEBUG_FIREWALL_MODE=nftables for tailscaled";
    };
  };

  config = lib.mkIf cfg.enable {
    services.tailscale = {
      enable = true;
      authKeyFile = lib.mkIf (cfg.authKeyFile != null) cfg.authKeyFile;
      port = lib.mkIf (cfg.port != null) cfg.port;
    };

    systemd.services.tailscaled.serviceConfig.Environment = lib.mkIf cfg.useNftables [
      "TS_DEBUG_FIREWALL_MODE=nftables"
    ];

    networking.firewall.interfaces.${tsCfg.interfaceName}.allowedUDPPorts = [ tsCfg.port ];
  };
}
