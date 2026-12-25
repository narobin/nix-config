_: {
  imports = [
    ../workstation-shared
    ../core-nixos

    ./audio.nix
    ./bluetooth.nix
    ./desktop.nix
    ./printing.nix
  ];

  options.my.profiles.workstation = { };

  config = {
    programs.nix-ld.enable = true;
    assertions = [ ];
  };
}
