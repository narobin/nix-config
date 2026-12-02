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

          http = lib.mkIf cfg.configureTailscale {
            server_port = 8123;
            use_x_forwarded_for = true;
            trusted_proxies = [
              "127.0.0.1"
              "::1"
            ];
          };

          "automation ui" = "!include automations.yaml";
          "scene ui" = "!include scenes.yaml";
          "script ui" = "!include scripts.yaml";
        };
      };

      services.tailscale.butler.services.hass = lib.mkIf cfg.configureTailscale {
        https = config.services.home-assistant.config.http.server_port;
      };
    };
}
