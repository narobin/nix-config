{
  osConfig,
  pkgs,
  lib,
  ...
}:
lib.mkIf osConfig.my.profiles.core.enableGui {
  programs.ghostty = {
    enable = true;

    package = if pkgs.stdenv.hostPlatform.isDarwin then pkgs.ghostty-bin else pkgs.ghostty;

    enableFishIntegration = true;
    enableZshIntegration = true;

    settings = { };
  };
}
