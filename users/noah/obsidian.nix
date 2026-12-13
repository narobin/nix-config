{ my, ... }:
{
  programs.obsidian = {
    enable = my.profiles.core.enableGui;
    cli.enable = true;
  };
}
