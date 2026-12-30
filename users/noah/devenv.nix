{ inputs, pkgs, ... }:
{
  programs = {
    direnv = {
      enable = true;
      nix-direnv.enable = true;
      enableZshIntegration = true;
      enableFishIntegration = true;
    };

    devenv = {
      enable = true;
      package = inputs.devenv.packages.${pkgs.stdenv.hostPlatform.system}.devenv;
      enableFishIntegration = true;
    };
  };
}
