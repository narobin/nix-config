{ config, lib, ... }:
let
  cfg = config.my.services.internalVhosts;
in
{
  options.my.services.internalVhosts = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.submodule {
        options = {
          ips = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            default =
              if config.my.hostName != null then config.my.hosts.${config.my.hostName}.tailscaleIPs else [ ];
            description = "IP addresses published in Blocky customDNS for this domain";
          };

          vhost = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            default = { };
            description = "Extra attributes merged into services.nginx.virtualHosts.<domain>";
          };

          acmeWaitForStepCa = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "Order acme-order-renew-<domain>.service after step-ca.service";
          };
        };
      }
    );
    default = { };
    description = "Internal DNS, Nginx SSL vhost, and ACME ordering entries";
  };

  config = lib.mkIf (cfg != { }) {
    services = {
      blocky.settings.customDNS.mapping = lib.mapAttrs (_: v: lib.concatStringsSep "," v.ips) cfg;

      nginx.virtualHosts = lib.mapAttrs (
        _: v:
        lib.mkMerge [
          {
            enableACME = true;
            forceSSL = true;
          }
          v.vhost
        ]
      ) cfg;
    };

    systemd.services = lib.mapAttrs' (
      domain: _:
      lib.nameValuePair "acme-order-renew-${domain}" {
        after = [ "step-ca.service" ];
        wants = [ "step-ca.service" ];
      }
    ) (lib.filterAttrs (_: v: v.acmeWaitForStepCa) cfg);
  };
}
