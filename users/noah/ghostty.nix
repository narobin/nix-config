{ pkgs, ... }:
{
  programs.ghostty = {
    enable = true;

    package = if pkgs.stdenv.hostPlatform.isDarwin then pkgs.ghostty-bin else pkgs.ghostty;

    enableFishIntegration = true;
    enableZshIntegration = true;

    settings = {
      # Conditional theme pair works around ghostty-org/ghostty#13604 so mode 2031 / DSR 996 tracks OS appearance.
      theme = "light:Gruvbox Light,dark:Gruvbox Dark";
    };
  };
}
