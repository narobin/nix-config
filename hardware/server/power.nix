{ lib, pkgs, ... }: {
  systemd.sleep.settings.Sleep = {
    AllowSuspend = "no";
    AllowHibernation = "no";
    AllowHybridSleep = "no";
    AllowSuspendThenHibernate = "no";
  };

  powerManagement = {
    enable = true;
    cpuFreqGovernor = lib.mkDefault "powersave";
    powertop.enable = false;
  };

  services = {
    thermald.enable = true;

    power-profiles-daemon.enable = false;

    tlp = {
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
  };

  environment.systemPackages = with pkgs; [
    powertop
    ethtool
    pciutils
    lm_sensors
  ];

}
