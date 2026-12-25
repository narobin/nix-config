{ lib, ... }:
{
  imports = [
    ../profiles/workstation-darwin
  ];

  system.primaryUser = "noah";

  my = {
    profiles.core.enableGui = true;
    users.users.noah.enable = true;
  };

  users.users.noah.uid = lib.mkForce 501;

  nixpkgs.hostPlatform = "aarch64-darwin";
  system.stateVersion = 7;
}
