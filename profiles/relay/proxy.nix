{ config, lib, ... }:
let
  mailHosts = lib.filterAttrs (_: h: lib.elem "mail" h.roles) config.my.hosts;
  mailHostNames = lib.attrNames mailHosts;
  mkBackendServers =
    portAttr:
    lib.concatMapStringsSep "\n        " (
      name:
      let
        h = mailHosts.${name};
      in
      "server ${name} ${h.tailscaleIpv4}:${toString h.ports.${portAttr}} send-proxy-v2 check inter 5s fall 3 rise 2"
    ) mailHostNames;
in
{
  assertions = [
    {
      assertion = mailHosts != { };
      message = "relay profile requires at least one host with the 'mail' role in my.hosts";
    }
  ]
  ++ lib.concatLists (
    lib.mapAttrsToList (name: h: [
      {
        assertion = h.tailscaleIpv4 != null;
        message = "mail host '${name}' must have a Tailscale IPv4 address for HAProxy relay";
      }
      {
        assertion =
          (h.ports ? stalwartSmtp)
          && (h.ports ? stalwartSmtps)
          && (h.ports ? stalwartImaps)
          && (h.ports ? stalwartHttps);
        message = "mail host '${name}' must define ports.stalwartSmtp, ports.stalwartSmtps, ports.stalwartImaps, and ports.stalwartHttps for HAProxy relay";
      }
    ]) mailHosts
  );

  services.haproxy = {
    enable = true;
    config = ''
      global
        log /dev/log local0
        daemon
        maxconn 4096

      defaults
        mode tcp
        log global
        option tcplog
        timeout connect 5s
        timeout client 1m
        timeout server 1m

      frontend ft_smtp_25
        bind :25
        stick-table type ip size 100k expire 30s store conn_cur,conn_rate(10s)
        tcp-request connection track-sc0 src
        tcp-request connection reject if { sc0_conn_cur gt 20 } || { sc0_conn_rate gt 30 }
        default_backend bk_stalwart_smtp

      backend bk_stalwart_smtp
        balance roundrobin
        ${mkBackendServers "stalwartSmtp"}

      frontend ft_smtps_465
        bind :465
        stick-table type ip size 100k expire 30s store conn_cur,conn_rate(10s)
        tcp-request connection track-sc0 src
        tcp-request connection reject if { sc0_conn_cur gt 20 } || { sc0_conn_rate gt 30 }
        default_backend bk_stalwart_smtps

      backend bk_stalwart_smtps
        balance roundrobin
        ${mkBackendServers "stalwartSmtps"}

      frontend ft_imaps_993
        bind :993
        stick-table type ip size 100k expire 30s store conn_cur,conn_rate(10s)
        tcp-request connection track-sc0 src
        tcp-request connection reject if { sc0_conn_cur gt 20 } || { sc0_conn_rate gt 30 }
        default_backend bk_stalwart_imaps

      backend bk_stalwart_imaps
        balance roundrobin
        ${mkBackendServers "stalwartImaps"}

      frontend ft_https_443
        bind :443
        stick-table type ip size 100k expire 30s store conn_cur,conn_rate(10s)
        tcp-request connection track-sc0 src
        tcp-request connection reject if { sc0_conn_cur gt 20 } || { sc0_conn_rate gt 30 }
        default_backend bk_stalwart_https

      backend bk_stalwart_https
        balance roundrobin
        ${mkBackendServers "stalwartHttps"}
    '';
  };

  networking.firewall.interfaces.${config.my.profiles.relay.externalInterface}.allowedTCPPorts = [
    25
    443
    465
    993
  ];
}
