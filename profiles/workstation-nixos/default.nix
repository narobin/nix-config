{ lib, config, ... }:
let
  cfg = config.my.profiles.workstation;
in
{
  imports = [
    ../workstation-shared
    ../core-nixos

    ./audio.nix
    ./bluetooth.nix
    ./desktop.nix
    ./printing.nix
    ./remote-desktop.nix
  ];

  options.my.profiles.workstation = {
    remote-desktop = {
      enable = lib.mkEnableOption "remote desktop host";
      user = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
      };
    };
  };

  config = {
    programs.nix-ld.enable = true;

    assertions = [
      {
        assertion = cfg.remote-desktop.enable -> cfg.remote-desktop.user != null;
        message = "services.remote-desktop.user must be set when remote-desktop is enabled";
      }
    ];
  };
}
