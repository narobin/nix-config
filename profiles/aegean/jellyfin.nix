{ config, ... }:
let
  dataDir = "/srv/jellyfin";
  enableHardwareAcceleration = config.my.profiles.core.renderDevice != null;
in
{
  services.jellyfin = {
    enable = true;
    openFirewall = true;

    inherit dataDir;

    hardwareAcceleration = {
      enable = enableHardwareAcceleration;
      type = "nvenc";
      device = config.my.profiles.core.renderDevice;
    };
  };

  my.services.tailscale-butler.services.jellyfin = {
    https = 8096;
  };
}
