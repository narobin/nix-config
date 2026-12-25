{ config, ... }:
{
  sops.secrets = {
    "mosquitto/homeassistant-password" = { };
    "mosquitto/rtlamr2mqtt-password" = { };
  };

  services.mosquitto = {
    enable = true;
    listeners = [
      {
        # podman0 (10.88.0.1) is created lazily by Podman, so bind wildcard and rely on nftables + auth.
        address = "0.0.0.0";
        omitPasswordAuth = false;
        settings.allow_anonymous = false;
        users = {
          homeassistant = {
            passwordFile = config.sops.secrets."mosquitto/homeassistant-password".path;
            acl = [ "readwrite #" ];
          };
          rtlamr2mqtt = {
            passwordFile = config.sops.secrets."mosquitto/rtlamr2mqtt-password".path;
            acl = [
              "write rtlamr/#"
              "write homeassistant/sensor/#"
              "read homeassistant/status"
            ];
          };
        };
      }
    ];
  };
}
