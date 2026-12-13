{ lib, config, ... }:
let
  cfg = config.my.hardware.gpu.nvidia;
in
lib.mkIf cfg.enable {
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true;
    };
    nvidia = {
      modesetting.enable = true;
      nvidiaPersistenced = true;
      powerManagement.enable = true;
      nvidiaSettings = true;
    }
    // lib.optionalAttrs cfg.legacy {
      branch = "legacy_580";
      open = false;
    };
  };

  boot.extraModprobeConfig = ''
    options nvidia_drm modeset=1 fbdev=0
    options nvidia_modeset vblank_sem_control=0
  '';
}
