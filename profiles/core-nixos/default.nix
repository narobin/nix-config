{ pkgs, ... }: {
  imports = [
    ../core-shared

    ./boot.nix
    ./locale.nix
    ./networking.nix
    ./nix.nix
    ./packages.nix
    ./security.nix
    ./sops.nix
    ./ssh.nix
    ./system.nix
  ];

  options.my.profiles.core = { };

  config.assertions = [
    {
      assertion = pkgs.stdenv.hostPlatform.isLinux;
      message = "the core-nixos profile can only be used by Linux machines";
    }
  ];
}
