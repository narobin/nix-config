{
  config,
  osConfig,
  lib,
  ...
}:
let
  userName = config.home.username;
  hasUser = osConfig.my.users.users ? ${userName};
  userCfg = if hasUser then osConfig.my.users.users.${userName}.syncthing else null;
  host = osConfig.my.hostName;
  active =
    hasUser
    && osConfig.my.services.syncthing.enable
    && userCfg.enable
    && host != null
    && (userCfg.devices ? ${host});
  syncPort = 22000 + userCfg.portOffset;
  discoveryPort = 21027 + userCfg.portOffset;
  guiPort = 8384 + userCfg.portOffset;
in
{
  config = lib.mkIf active {
    services.syncthing = {
      enable = true;
      cert = osConfig.sops.secrets."syncthing/${userName}/${host}/cert".path;
      key = osConfig.sops.secrets."syncthing/${userName}/${host}/key".path;
      guiAddress = "127.0.0.1:${toString guiPort}";
      overrideFolders = true;
      overrideDevices = true;
      settings = {
        options = {
          listenAddresses = [
            "tcp://:${toString syncPort}"
            "quic://:${toString syncPort}"
          ];
          localAnnouncePort = discoveryPort;
        };
        devices = lib.mapAttrs (_: d: { inherit (d) id; }) userCfg.devices;
        inherit (userCfg) folders;
      };
    };
  };
}
