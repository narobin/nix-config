{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.my;
  inherit (pkgs.stdenv.hostPlatform) isDarwin;
  currentHost = if cfg.hostName != null then cfg.hosts.${cfg.hostName} or null else null;
in
{
  options.my = {
    hostName = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Identifier of the current host in my.hosts";
    };

    network = {
      tailnetDomain = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "example.ts.net";
        description = "Tailscale tailnet MagicDNS domain";
      };
    };

    hosts = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule (
          { name, config, ... }:
          {
            options = {
              hostName = lib.mkOption {
                type = lib.types.str;
                default = name;
                description = "Short hostname for this machine";
              };

              domain = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = null;
                description = "Optional domain suffix used for Darwin FQDN hostName";
              };

              computerName = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = null;
                description = "Human-readable computer name (Darwin)";
              };

              tailscaleIPs = lib.mkOption {
                type = lib.types.listOf lib.types.str;
                default = [ ];
                description = "Tailscale IP addresses assigned to this host";
              };

              tailscaleIpv4 = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = lib.findFirst (ip: !lib.hasInfix ":" ip) null config.tailscaleIPs;
                readOnly = true;
                description = "Primary Tailscale IPv4 address derived from tailscaleIPs";
              };

              tailnetFqdn = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default =
                  if cfg.network.tailnetDomain != null then
                    "${config.hostName}.${cfg.network.tailnetDomain}"
                  else
                    null;
                readOnly = true;
                description = "Tailnet MagicDNS FQDN derived from hostName and my.network.tailnetDomain";
              };

              roles = lib.mkOption {
                type = lib.types.listOf lib.types.str;
                default = [ ];
                description = "Logical roles assigned to this host";
              };

              ports = lib.mkOption {
                type = lib.types.attrsOf lib.types.port;
                default = { };
                description = "Service ports exposed by this host across the fleet";
              };
            };
          }
        )
      );
      default = { };
      description = "Fleet host declarations";
    };
  };

  config = {
    assertions = lib.optionals (cfg.hostName != null) [
      {
        assertion = currentHost != null;
        message = "my.hostName (${cfg.hostName}) must exist in my.hosts";
      }
    ];

    networking = lib.mkIf (currentHost != null) (
      {
        hostName = lib.mkDefault (
          if isDarwin && currentHost.domain != null then
            "${currentHost.hostName}.${currentHost.domain}"
          else
            currentHost.hostName
        );
      }
      // lib.optionalAttrs isDarwin {
        localHostName = lib.mkDefault currentHost.hostName;
        computerName = lib.mkIf (currentHost.computerName != null) (lib.mkDefault currentHost.computerName);
      }
    );
  };
}
