{ pkgs, ... }: {
  boot.kernelPackages = pkgs.linuxPackages;

  services.thermald.enable = true;

  hardware.enableRedistributableFirmware = true;

  hardware.cpu.intel.updateMicrocode = true;

  hardware.graphics = {
    extraPackages = with pkgs; [
      intel-media-driver
    ];
  };

}
