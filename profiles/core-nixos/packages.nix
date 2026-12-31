{
  config,
  pkgs,
  lib,
  ...
}:
{
  programs.mtr.enable = true;

  environment.systemPackages =
    with pkgs;
    [
      tcpdump
      netcat-openbsd
      ethtool
      strace
      smartmontools
      pciutils
      usbutils
      ghostty.terminfo
    ]
    ++ lib.optionals config.my.profiles.core.enableGui [
      wl-clipboard
      rofi
    ];
}
