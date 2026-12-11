{ ... }:
{
  homebrew = {
    enable = true;

    brews = [
      "mas"
      "mole"
    ];

    casks = [
      "affinity"
      "ungoogled-chromium"
      "logi-options+"
      "zen"
      "onedrive"
      "moonlight"
      "zotero"
      "microsoft-teams"
    ];

    masApps = {
      "Reeder" = 6475002485;
      "Things" = 904280696;
      "Numbers" = 361304891;
      "Excel" = 462058435;
      "Amphetamine" = 937984704;
    };

    onActivation = {
      autoUpdate = true;
      upgrade = true;
      cleanup = "zap";
    };

    enableZshIntegration = true;
    enableFishIntegration = true;
  };
}
