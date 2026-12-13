{ config, ... }:
{
  programs._1password-gui.enable = config.my.profiles.core.enableGui;
  programs._1password.enable = true;
}
