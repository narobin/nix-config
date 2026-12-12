{ config, lib, ... }:
{
  options.services.smart-home = {
    enable = lib.mkEnableOption "smart home";
    configureTailscale = lib.mkEnableOption "tailscale-hass-serve";
  };

  config =
    let
      cfg = config.services.smart-home;
    in
    lib.mkIf cfg.enable {
      services.home-assistant = {
        enable = true;

        extraComponents = [
          "isal"
          "mqtt"
          "matter"
          "thread"
          "roomba"
          "ecobee"
          "systemmonitor"
          "apple_tv"
          "tailscale"
        ];

        config = {
          default_config = { };

          homeassistant = {
            unit_system = "metric";
          };

          "automation ui" = "!include automations.yaml";
          "scene ui" = "!include scenes.yaml";
          "script ui" = "!include scripts.yaml";

          "automation manual" = "!include ${./hass/automations.yaml}";
          "scene manual" = "!include ${./hass/scenes.yaml}";
          template = "!include ${./hass/template.yaml}";
        };
      };

      services.tailscale.butler.services.hass = lib.mkIf cfg.configureTailscale {
        https = 8123;
      };
    };
}
