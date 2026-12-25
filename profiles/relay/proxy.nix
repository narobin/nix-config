_: {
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
        server stalwart 100.106.147.120:10025 send-proxy-v2

      frontend ft_smtps_465
        bind :465
        stick-table type ip size 100k expire 30s store conn_cur,conn_rate(10s)
        tcp-request connection track-sc0 src
        tcp-request connection reject if { sc0_conn_cur gt 20 } || { sc0_conn_rate gt 30 }
        default_backend bk_stalwart_smtps

      backend bk_stalwart_smtps
        server stalwart 100.106.147.120:10465 send-proxy-v2
    '';
  };

  networking.firewall.interfaces."ens3".allowedTCPPorts = [
    25
    465
  ];
}
