{ pkgs, ... }: {
  imports = [
    ../core-shared

    ./networking.nix
    ./nix.nix
    ./security.nix
    ./system.nix
  ];

  options.my.profiles.core = { };

  config.assertions = [
    {
      assertion = pkgs.stdenv.hostPlatform.isDarwin;
      message = "the core-darwin role can only be used by darwin machines";
    }
  ];
}
