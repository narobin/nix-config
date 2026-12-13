{ ... }:
{
  imports = [
    ../../modules/darwin
    ../../users/cabine
  ];

  system.primaryUser = "cabine";

  networking = {
    hostName = "throne-console.cabine.me";
    localHostName = "throne-console";
    computerName = "Throne Console";
  };

  nixpkgs.hostPlatform = "aarch64-darwin";
  system.stateVersion = 6;
}
