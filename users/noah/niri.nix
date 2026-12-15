{
  osConfig,
  lib,
  pkgs,
  ...
}:
{
  xdg.configFile =
    lib.optionalAttrs (osConfig.my.profiles.core.enableGui && !pkgs.stdenv.hostPlatform.isDarwin)
      {
        "niri/config.kdl".source = ./resources/niri.kdl;
      };
}
