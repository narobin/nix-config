_: {
  services.mosquitto = {
    enable = true;
    listeners = [
      {
        address = "0.0.0.0";
        acl = [ "pattern readwrite #" ];
        omitPasswordAuth = true;
        settings.allow_anonymous = true;
      }
    ];
  };

  networking.firewall.allowedTCPPorts = [ 1883 ];
}
