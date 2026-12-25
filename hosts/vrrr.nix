{ modulesPath, ... }:
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")

    ../hardware/server
    ../hardware/cpu
    ../hardware/gpu
    ../hardware/nixos

    ../profiles/core-nixos
    ../profiles/kybernet
    # ../profiles/orange
    ../profiles/server
    ../profiles/workstation-nixos
    ../profiles/gaming
    ../profiles/smart-home
    ../profiles/aegean
  ];

  networking.hostName = "vrrr";
  nixpkgs.hostPlatform = "x86_64-linux";
  system.stateVersion = "26.05";

  my = {
    hardware = {
      gpu.nvidia = {
        enable = true;
        legacy = true;
      };
      cpu.intel.enable = true;
    };

    profiles = {
      core = {
        enableGui = true;
        enableWireless = false;
        renderDevice = "/dev/dri/by-path/pci-0000:01:00.0-render";
      };

      kybernet = {
        baseDomain = "kyber.land";
        cloudflareTunnelId = "6b54e053-ba1a-4ea9-adf4-183bd84226c0";
        tailscaleIPs = [
          "100.106.147.120"
          "fd7a:115c:a1e0::b130:9379"
        ];
      };

      smart-home.metering = {
        enable = true;
        waterMeterId = "1551542066";
        energyMeterId = "43724105";
      };

      workstation.remote-desktop = {
        enable = true;
        user = "noah";
      };

      aegean = {
        baseDomain = "aegean-penny.ts.net";
        idmRoot = "narobin.com";
      };
    };

    users.users.noah.enable = true;
  };

  boot = {
    initrd = {
      availableKernelModules = [
        "xhci_pci"
        "ahci"
        "nvme"
        "usb_storage"
        "usbhid"
        "sd_mod"
      ];
      kernelModules = [ ];
    };
    kernelModules = [ "kvm-intel" ];
    extraModulePackages = [ ];
  };

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-uuid/0f8a4ebc-5ddd-47aa-8d59-82ccf616b524";
      fsType = "btrfs";
      options = [
        "subvol=root"
        "compress=zstd"
      ];
    };

    "/home" = {
      device = "/dev/disk/by-uuid/0f8a4ebc-5ddd-47aa-8d59-82ccf616b524";
      fsType = "btrfs";
      options = [
        "subvol=home"
        "compress=zstd"
      ];
    };

    "/nix" = {
      device = "/dev/disk/by-uuid/0f8a4ebc-5ddd-47aa-8d59-82ccf616b524";
      fsType = "btrfs";
      options = [
        "subvol=nix"
        "compress=zstd"
        "noatime"
      ];
    };

    "/boot" = {
      device = "/dev/disk/by-uuid/F6AC-C260";
      fsType = "vfat";
      options = [
        "fmask=0077"
        "dmask=0077"
      ];
    };

    "/srv" = {
      device = "/dev/disk/by-uuid/3b251af7-3996-4d12-8b6e-22cdf684d555";
      fsType = "btrfs";
      options = [
        "compress=zstd"
        "noatime"
      ];
    };

    "/snapshots" = {
      device = "/dev/disk/by-uuid/44c47a83-520c-4538-a52c-cc88873684ad";
      fsType = "btrfs";
      options = [ "noatime" ];
    };

    "/swap" = {
      device = "/dev/disk/by-uuid/0f8a4ebc-5ddd-47aa-8d59-82ccf616b524";
      fsType = "btrfs";
      options = [
        "subvol=swap"
        "noatime"
      ];
    };
  };

  swapDevices = [
    {
      device = "/swap/swapfile";
      size = 32 * 1024;
    }
  ];
}
