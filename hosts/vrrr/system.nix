{ pkgs, lib, ... }: {
  systemd.sleep.settings.Sleep = {
    AllowSuspend = "no";
    AllowHibernation = "no";
    AllowHybridSleep = "no";
    AllowSuspendThenHibernate = "no";
  };

  services.power-profiles-daemon.enable = false;

  boot.kernelPackages = pkgs.linuxPackages;

  services.thermald.enable = true;

  powerManagement = {
    enable = true;
    cpuFreqGovernor = lib.mkDefault "powersave";
    powertop.enable = false;
  };

  services.tlp = {
    enable = true;
    settings = {
      CPU_SCALING_GOVERNOR_ON_AC = "powersave";
      # "balance_power" keeps server latency snappy; use "power" for max idle savings
      CPU_ENERGY_PERF_POLICY_ON_AC = "balance_power";
      CPU_BOOST_ON_AC = 1;

      # Pairs with BIOS ASPM enabled on your Z170X-UD5 TH
      PCIE_ASPM_ON_AC = "powersupersave";

      # Allows deeper CPU package C-states without the drive-drop risks of "min_power"
      SATA_LINKPWR_ON_AC = "med_power_with_dipm";

      # Enable PCIe runtime PM globally, EXCEPT for the Intel I219-V NIC (e1000e)
      RUNTIME_PM_ON_AC = "auto";
      RUNTIME_PM_DRIVER_DENYLIST = "e1000e mei_me";

      # Keep Wake-on-LAN active for remote recovery after a shutdown or power outage
      WOL_DISABLE = "N";

      # Power down unused USB ports, onboard audio codec, and NMI watchdog interrupts
      USB_AUTOSUSPEND = 1;
      SOUND_POWER_SAVE_ON_AC = 1;
      SOUND_POWER_SAVE_CONTROLLER = "Y";
      NMI_WATCHDOG = 0;
    };
  };

  hardware.enableRedistributableFirmware = true;

  hardware.cpu.intel.updateMicrocode = true;

  # NVIDIA
  # TODO: move to module with option
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;
    nvidiaPersistenced = true;
    open = false;
    powerManagement.enable = true;
    nvidiaSettings = true;
    branch = "legacy_580";
  };

  boot.extraModprobeConfig = ''
    options nvidia_drm modeset=1 fbdev=0
    options nvidia_modeset vblank_sem_control=0
  '';

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver
    ];
  };

  environment.systemPackages = with pkgs; [
    powertop
    ethtool
    pciutils
    lm_sensors
  ];
}
