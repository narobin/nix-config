{ ... }:
{
  imports = [
    ../../profiles/core-darwin
    ../../profiles/workstation-darwin

    ../../hardware/darwin

    ../../users/noah
  ];

  system.primaryUser = "noah";

  my.profiles.core.enableGui = true;

  services.tailscale.enable = true;

  networking.hostName = "codifier.narobin.com";
  networking.localHostName = "codifier";
  networking.computerName = "Codifier";
  nixpkgs.hostPlatform = "aarch64-darwin";
  system.stateVersion = 7;
}
