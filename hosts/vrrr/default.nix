{ ... }:
{
  imports = [
    ../../modules/nixos
    ../../modules/shared
    ../../home/noah
    ./hardware.nix
    ./system.nix
    ../../profiles/kybernet
  ];

  mySystem = {
    enableGui = true;
    enableWireless = false;
    renderDevice = "/dev/dri/by-path/pci-0000:01:00.0-render";
  };

  jellyfin = {
    enable = true;
    configureTailscale = true;
    hardwareAcceleration.enable = true;
  };

  services.cloudflared.enable = true;

  kanidm.server.enable = true;

  services.tailscale = {
    enable = true;
    # serve.enable = true;
    butler.enable = true;
    domainRoot = ".aegean-penny.ts.net";
  };

  services.immich = {
    enable = true;
    configureKanidm = true;
    configureTailscale = true;
  };

  services.forgejo = {
    enable = true;
    configureKanidm = true;
    configureTailscale = true;
  };

  services.vaultwarden = {
    enable = true;
    configureKanidm = true;
    configureTailscale = true;
  };

  services.blocky.enable = true;

  services.remote-desktop = {
    enable = true;
    user = "noah";
  };

  services.miniflux = {
    enable = true;
    configureKanidm = true;
    configureTailscale = true;
  };

  services.smart-home = {
    enable = true;
    enableMQTT = true;
    enableMetering = true;
    waterMeterId = "1551542066";
    energyMeterId = "43724105";
    configureTailscale = true;
  };

  my.profiles.kybernet = {
    enable = true;
    baseDomain = "kyber.land";
    cloudflareTunnelId = "6b54e053-ba1a-4ea9-adf4-183bd84226c0";
  };

  networking.hostName = "vrrr";
  nixpkgs.hostPlatform = "x86_64-linux";
  system.stateVersion = "26.05";
}
