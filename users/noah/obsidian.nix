{ osConfig, ... }:
{
  programs.obsidian = {
    enable = osConfig.my.profiles.core.enableGui;
    cli.enable = true;
    vaults."coppermind" = {
      target = "coppermind";
    };
  };

  services.syncthing.settings.folders."coppermind" = {
    path = "~/coppermind";
    devices = [
      "codifier"
      "vrrr"
      "noahs-iphone"
    ];
  };
}
