{ config, ... }:
let
  profileCfg = config.my.profiles.kybernet;
  # domain = "matrix.${profileCfg.baseDomain}";
in
{
  my.services.cloudflareTunnels.kybernet = {
    tunnelName = profileCfg.cloudflareTunnelId;
    tunnelId = profileCfg.cloudflareTunnelId;
  };
}
