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

    ../../users/noah

    # Legacy
    ../../modules/nixos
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
    };
  };

  # Legacy

  jellyfin = {
    enable = true;
    configureTailscale = true;
    hardwareAcceleration.enable = true;
  };

  kanidm.server.enable = true;

  services = {
    cloudflared.enable = true;

    tailscale = {
      enable = true;
      # serve.enable = true;
      butler.enable = true;
      domainRoot = ".aegean-penny.ts.net";
    };

    immich = {
      enable = true;
      configureKanidm = true;
      configureTailscale = true;
    };

    forgejo = {
      enable = true;
      configureKanidm = true;
      configureTailscale = true;
    };

    vaultwarden = {
      enable = true;
      configureKanidm = true;
      configureTailscale = true;
    };

    blocky.enable = true;

    remote-desktop = {
      enable = true;
      user = "noah";
    };

    miniflux = {
      enable = true;
      configureKanidm = true;
      configureTailscale = true;
    };

    smart-home = {
      enable = true;
      enableMQTT = true;
      enableMetering = true;
      waterMeterId = "1551542066";
      energyMeterId = "43724105";
      configureTailscale = true;
    };
  };

  networking.hostName = "vrrr";
  nixpkgs.hostPlatform = "x86_64-linux";
  system.stateVersion = "26.05";
}
