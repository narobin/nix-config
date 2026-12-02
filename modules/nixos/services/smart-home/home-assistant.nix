{ config, lib, ... }:
{
  options.services.smart-home = {
    enable = lib.mkEnableOption "smart home";
  };

  config =
    let
      cfg = config.services.smart-home;
    in
    lib.mkIf cfg.enable {
      services.home-assistant = {
        enable = true;
        # openFirewall = true;

        extraComponents = [
          "isal"
          "mqtt"
          "matter"
          "thread"
          "roomba"
          "ecobee"
        ];

        config = {
          homeassistant = {
            unit_system = "metric";
          };

          "automation ui" = "!include automations.yaml";
          "scene ui" = "!include scenes.yaml";
          "script ui" = "!include scripts.yaml";
        };
      };
    };
}
