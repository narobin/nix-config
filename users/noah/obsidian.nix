{ osConfig, lib, ... }:
lib.mkIf osConfig.my.profiles.core.enableGui {
  programs.obsidian = {
    enable = true;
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
