{
  config,
  lib,
  ...
}:
let
  cfg = config.my.profiles.smart-home.metering;
  mqttPort = (builtins.head config.services.mosquitto.listeners).port;
in
lib.mkIf cfg.enable {
  assertions = [
    {
      assertion = cfg.waterMeterId != null;
      message = "water meter ID must be set when water metering is enabled";
    }
  ];

  hardware.rtl-sdr.enable = true;

  sops.templates."rtlamr2mqtt.yaml" = {
    mode = "0400";
    content = ''
      mqtt:
        host: "10.88.0.1"
        port: ${toString mqttPort}
        user: "rtlamr2mqtt"
        password: "${config.sops.placeholder."mosquitto/rtlamr2mqtt-password"}"
        ha_autodiscovery: true
      meters:
        - id: "${cfg.waterMeterId}"
          name: "Water Meter"
          protocol: "r900"
          unit_of_measurement: "ft³"
          icon: "mdi:water"
          format: "######.##"
          state_class: "total_increasing"
          device_class: "water"
    '';
  };

  virtualisation.oci-containers.containers."rtlamr2mqtt" = {
    # TODO: pin to an immutable @sha256: digest from docker.io
    image = "docker.io/allangood/rtlamr2mqtt:latest";
    volumes = [
      "${config.sops.templates."rtlamr2mqtt.yaml".path}:/etc/rtlamr2mqtt.yaml:ro"
    ];
    extraOptions = [
      # TODO: restrict to a udev symlink for the RTL-SDR dongle instead of the entire USB bus
      "--device=/dev/bus/usb"
      "--cap-drop=ALL"
      "--read-only"
      "--tmpfs=/tmp:rw,noexec,nosuid,size=16m"
      "--tmpfs=/run:rw,noexec,nosuid,size=16m"
      "--security-opt=no-new-privileges"
    ];
  };

  networking.firewall.interfaces."podman0".allowedTCPPorts = [ mqttPort ];
}
