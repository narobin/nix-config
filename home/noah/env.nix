{ ... }:
{
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableFishIntegration = true;
    enableZshIntegration = true;
  };

  programs.devenv = {
    enable = true;
    enableFishIntegration = true;
  };
}
