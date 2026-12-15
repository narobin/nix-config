{ lib, ... }:
{
  imports = [
    ../../profiles/workstation-darwin

    ../../hardware/darwin

    # ../../users/noah
  ];

  system.primaryUser = "noah";

  my = {
    profiles.core.enableGui = true;
    users.users.noah.enable = true;
  };

  users.users.noah.uid = lib.mkForce 501;

  networking = {
    hostName = "codifier.narobin.com";
    localHostName = "codifier";
    computerName = "Codifier";
  };

  nixpkgs.hostPlatform = "aarch64-darwin";
  system.stateVersion = 7;
}
