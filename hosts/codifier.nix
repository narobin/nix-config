_: {
  imports = [
    ../profiles/workstation-darwin
  ];

  my = {
    profiles.core.enableGui = true;
    users.users.noah.enable = true;
  };

  nixpkgs.hostPlatform = "aarch64-darwin";
  system.stateVersion = 7;
}
