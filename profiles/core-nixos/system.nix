_: {
  system.autoUpgrade = {
    enable = true;
    flake = "github:narobin/nix-config";
    dates = "03:00";
    randomizedDelaySec = "2h";
    fixedRandomDelay = true;
    upgrade = false;
    allowReboot = true;
    rebootWindow = {
      lower = "03:00";
      upper = "05:00";
    };
  };
}
