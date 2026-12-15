{ osConfig, pkgs, ... }:
{
  programs.ghostty = {
    enable = osConfig.my.profiles.core.enableGui;

    package = if pkgs.stdenv.hostPlatform.isDarwin then pkgs.ghostty-bin else pkgs.ghostty;

    enableFishIntegration = true;
    enableZshIntegration = true;

    settings = { };
  };
}
