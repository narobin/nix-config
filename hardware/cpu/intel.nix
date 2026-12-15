{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.hardware.cpu.intel;
in
{
  options.my.hardware.cpu.intel = {
    enable = lib.mkEnableOption "intel support";
  };

  config = lib.mkIf cfg.enable {
    hardware = {
      cpu.intel.updateMicrocode = true;

      graphics = {
        extraPackages = with pkgs; [
          intel-media-driver
        ];
      };
    };
  };
}
