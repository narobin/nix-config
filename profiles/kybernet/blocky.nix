{ config, ... }:
let
  profileCfg = config.my.profiles.kybernet;
in
{
  services = {
    blocky = {
      enable = true;
      settings = {
        ports = {
          dns = 53;
          http = "[::1]:4000";
          dohPath = "/dns-query";
        };
        trustedProxies = [
          "127.0.0.1/32"
          "::1/128"
        ];
        upstreams.groups.default = [
          "https://one.one.one.one/dns-query"
        ];
        bootstrapDns = {
          upstream = "https://one.one.one.one/dns-query";
          ips = [
            "1.1.1.1"
            "1.0.0.1"
          ];
        };
        blocking = {
          denylists = {
            ads = [
              "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/wildcard/pro.txt"
            ];
          };
          clientGroupsBlock = {
            default = [
              "ads"
            ];
          };
        };
        caching = {
          minTime = "5m";
          maxTime = "30m";
          prefetching = true;
        };
        customDNS.mapping."dns.internal" = builtins.concatStringsSep "," profileCfg.tailscaleIPs;
      };
    };

    nginx = {
      upstreams.blocky_doh = {
        servers."[::1]:4000" = { };
        extraConfig = ''
          keepalive 32;
        '';
      };

      virtualHosts."dns.internal" = {
        enableACME = true;
        forceSSL = true;
        quic = true;
        http3 = true;

        locations."/dns-query" = {
          proxyPass = "http://blocky_doh";
          extraConfig = ''
            proxy_http_version 1.1;
            proxy_set_header Connection "";
            proxy_set_header Forwarded "";
            proxy_set_header X-Forwarded-For $remote_addr;
            proxy_buffering off;

            add_header Alt-Svc 'h3=":443"; ma=86400' always;
            add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
            add_header X-Content-Type-Options "nosniff" always;
          '';
        };

        locations."/" = {
          extraConfig = ''
            return 404;
          '';
        };
      };
    };
  };

  networking.firewall.interfaces."tailscale0" = {
    allowedTCPPorts = [ 53 ];
    allowedUDPPorts = [ 53 ];
  };

  systemd.services."acme-dns.internal" = {
    after = [ "step-ca.service" ];
    wants = [ "step-ca.service" ];
  };
}
