{
  my,
  lib,
  pkgs,
  ...
}:
{
  xdg.configFile =
    lib.optionalAttrs (my.profiles.core.enableGui && !pkgs.stdenv.hostPlatform.isDarwin)
      {
        "niri/config.kdl".source = ./resources/niri.kdl;
      };
}
