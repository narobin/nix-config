_: {
  my = {
    network.tailnetDomain = "aegean-penny.ts.net";
    idm.rootDomain = "narobin.com";

    hosts = {
      vrrr = {
        roles = [
          "mail"
          "workstation"
        ];
        tailscaleIPs = [
          "100.106.147.120"
          "fd7a:115c:a1e0::b130:9379"
        ];
        ports = {
          stalwartSmtp = 10025;
          stalwartSmtps = 10465;
          stalwartImaps = 10993;
          stalwartHttps = 10443;
        };
      };

      astropath = {
        roles = [ "relay" ];
        tailscaleIPs = [
          "100.115.208.42"
          "fd7a:115c:a1e0::ff30:d02b"
        ];
      };

      codifier = {
        domain = "narobin.com";
        computerName = "Codifier";
        roles = [ "workstation" ];
      };

      throne-console = {
        domain = "cabine.me";
        computerName = "Throne Console";
        roles = [ "workstation" ];
      };
    };
  };
}
