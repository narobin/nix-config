{ my, pkgs, ... }:
{
  programs.ghostty = {
    enable = my.profiles.core.enableGui;

    package = if pkgs.stdenv.hostPlatform.isDarwin then pkgs.ghostty-bin else pkgs.ghostty;

    enableFishIntegration = true;
    enableZshIntegration = true;

    settings = { };
  };
}
