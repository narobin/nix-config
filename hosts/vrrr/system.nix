{ pkgs, ... }: {
  boot.kernelPackages = pkgs.linuxPackages;

  services.thermald.enable = true;

  hardware = {
    enableRedistributableFirmware = true;

    cpu.intel.updateMicrocode = true;

    graphics = {
      extraPackages = with pkgs; [
        intel-media-driver
      ];
    };
  };
}
