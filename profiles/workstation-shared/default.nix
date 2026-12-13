_: {
  imports = [
    ../core-shared

    ./1password.nix
    ./packages.nix
  ];

  options.my.profiles.workstation = { };

  config.assertions = [ ];
}
