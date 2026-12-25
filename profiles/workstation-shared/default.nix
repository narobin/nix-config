_: {
  imports = [
    ../core-shared

    ./1password.nix
    ./packages.nix
    ./syncthing.nix
  ];

  options.my.profiles.workstation = { };

  config.assertions = [ ];
}
