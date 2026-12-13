{ config, lib, ... }:
let
  cfg = config.my.profiles.core;
in
{
  sops = {
    secrets."wireless/unit_221-psk" = { };

    templates."wifi.env" = lib.mkIf cfg.enableWireless {
      owner = "wpa_supplicant";
      group = "wpa_supplicant";
      mode = "0400";

      content = ''
        UNIT_221_PSK=${config.sops.placeholder."wireless/unit_221-psk"}
      '';
    };
  };

  networking = {
    nftables.enable = true;

    firewall = {
      enable = true;
    };

    wireless = {
      enable = config.my.profiles.core.enableWireless;
      secretsFile = config.sops.templates."wifi.env".path;
      networks = {
        "Unit 221".pskRaw = "ext:UNIT_221_PSK";
      };
    };
  };
}
