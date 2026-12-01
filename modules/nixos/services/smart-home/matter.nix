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

      networking.firewall.interfaces."enp0s31f6".allowedUDPPorts = [
        5353 # mDNS
        5540 # matter comissioning
      ];
    };
}
