_: {
  imports = [
    ../profiles/core-darwin
  ];

  my.users.users.cabine.enable = true;

  nixpkgs.hostPlatform = "aarch64-darwin";
  system.stateVersion = 6;
}
