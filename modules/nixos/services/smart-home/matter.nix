{ config, lib, ... }:
{
  options.services.smart-home = { };

  config =
    let
      cfg = config.services.smart-home;
    in
    lib.mkIf cfg.enable {
      services.matterjs-server = {
        enable = true;
        listenAddress = "127.0.0.1";
        port = 5580;
        bluetoothSupport = false;
        extraArgs = [
          "--primary-interface=enp0s31f6"
        ];
      };

      # Ensure conntrack is loaded before systemd-sysctl applies UDP timeouts
      boot.kernelModules = [ "nf_conntrack" ];

      boot.kernel.sysctl = {
        "net.ipv6.conf.enp0s31f6.accept_ra" = 2;
        "net.ipv6.conf.enp0s31f6.accept_ra_rt_info_max_plen" = 64;

        "net.netfilter.nf_conntrack_udp_timeout" = 3700;
        "net.netfilter.nf_conntrack_udp_timeout_stream" = 3700;
      };

      networking.firewall = {
        # Prevent asymmetric Thread/Tailscale IPv6 packets from failing rpfilter
        checkReversePath = "loose";

        interfaces."enp0s31f6".allowedUDPPorts = [
          5353 # mDNS
          5540 # matter comissioning
        ];

        # Allow operational Matter UDP reports from the Thread mesh (fd00::/8) to ephemeral ports
        extraInputRules = ''
          iifname "enp0s31f6" ip6 saddr fd00::/8 udp dport 1024-65535 accept
        '';
      };
    };
}
