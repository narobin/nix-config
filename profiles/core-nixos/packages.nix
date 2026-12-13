{
  config,
  pkgs,
  lib,
  ...
}:
{
  environment.systemPackages =
    with pkgs;
    [
      tcpdump
    ]
    ++ lib.optionals config.my.profiles.core.enableGui [
      wl-clipboard
      rofi
    ];
}
