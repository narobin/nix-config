{ pkgs, ... }: {
  imports = [
    ../core-nixos
  ];

  options.my.profiles.server = { };

  config.assertions = [
    {
      assertion = pkgs.stdenv.hostPlatform.isLinux;
      message = "the server role can only be used by Linux machines";
    }
  ];
}
