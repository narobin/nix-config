{
  pkgs,
  config,
  lib,
  ...
}:
{
  imports = [
    ./home-assistant.nix
    ./meter.nix
    ./mqtt.nix
    ./matter.nix
  ];

  options.my.profiles.smart-home = {
    metering = {
      enable = lib.mkEnableOption "utility metering with rtlamr";
      waterMeterId = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
      };
      energyMeterId = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
      };
    };
  };

  config.assertions = [
    {
      assertion = pkgs.stdenv.hostPlatform.isLinux;
      message = "the smart-home profile can only be used by Linux machines";
    }
    {
      assertion = config.services.tailscale.enable && config.my.services.tailscale-butler.enable;
      message = "the smart-home profiles requires tailscale to be enabled";
    }
  ];
}
