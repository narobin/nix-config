{
  lib,
  config,
  pkgs,
  ...
}:
{
  imports = [
    ../core-shared

    ./1password.nix
    ./networking.nix
    ./packages.nix
    ./syncthing.nix
  ];

  options.my.profiles.workstation = {
    hostname = lib.mkOption {
      type = lib.types.str;
      default =
        if pkgs.stdenv.hostPlatform.isDarwin then
          config.networking.localHostName
        else
          config.networking.hostName;
      description = "hostname of the machine";
    };
  };

  config.assertions = [ ];
}
