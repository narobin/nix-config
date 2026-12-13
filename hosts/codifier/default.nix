{ ... }:
{
  imports = [
    ../../profiles/workstation-darwin

    ../../hardware/darwin

    ../../users/noah
  ];

  system.primaryUser = "noah";

  my.profiles.core.enableGui = true;

  networking = {
    hostName = "codifier.narobin.com";
    localHostName = "codifier";
    computerName = "Codifier";
  };

  nixpkgs.hostPlatform = "aarch64-darwin";
  system.stateVersion = 7;
}
