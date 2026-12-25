{ config, ... }:
let
  profileCfg = config.my.profiles.kybernet;
in
{
  my.services.cloudflareTunnels.kybernet = {
    tunnelName = profileCfg.cloudflareTunnelId;
    tunnelId = profileCfg.cloudflareTunnelId;
  };
}
