_: {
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
      "tesla_fleet"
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

  my.services.tailscale-butler.services.hass = {
    https = 8123;
  };
}
