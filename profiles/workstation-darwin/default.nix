_: {
  imports = [
    ../workstation-shared
    ../core-darwin

    ./brew.nix
  ];

  options.my.profiles.workstation = { };

  config.assertions = [ ];
}
