{ ... }:
{
  imports = [
    ../../modules/nixos
    ../../users/noah
    ../../users/cabine
  ];

  my.profiles.core.enableGui = false;

  networking.hostName = "servitor";
  nixpkgs.hostPlatform = "x86_64-linux";
  system.stateVersion = "26.05";
}
