{ ... }:
{
  imports = [
    ../modules/darwin
    ../users/cabine
  ];

  system.primaryUser = "cabine";

  nixpkgs.hostPlatform = "aarch64-darwin";
  system.stateVersion = 6;
}
