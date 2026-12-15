{ ... }:
{
  imports = [
    ../../hardware/server
    ../../hardware/gpu

    ../../profiles/core-nixos
    ../../profiles/kybernet
    ../../profiles/server
    ../../profiles/workstation-nixos
    ../../profiles/gaming
    ../../profiles/smart-home
    ../../profiles/aegean

    # ../../users/noah

    # Legacy
    ./hardware.nix
    ./system.nix
  ];

  my = {
    hardware.gpu.nvidia = {
      enable = true;
      legacy = true;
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

  # Legacy
  services.cloudflared.enable = true;

  networking.hostName = "vrrr";
  nixpkgs.hostPlatform = "x86_64-linux";
  system.stateVersion = "26.05";
}
