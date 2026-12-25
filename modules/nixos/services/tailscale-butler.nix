{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.services.tailscale-butler;
  tailscale = lib.getExe config.services.tailscale.package;

  tcpPortsType =
    lib.types.coercedTo (lib.types.either lib.types.port (lib.types.listOf lib.types.port))
      (
        v:
        lib.listToAttrs (
          map (p: {
            name = toString p;
            value = p;
          }) (lib.toList v)
        )
      )
      (lib.types.attrsOf lib.types.port);

  isValidPortKey =
    ext:
    builtins.stringLength ext <= 5
    && builtins.match "[1-9][0-9]*" ext != null
    && lib.toInt ext <= 65535;

  script = pkgs.writeShellScript "Butler" (
    lib.concatStringsSep "\n" (
      [ "${tailscale} serve reset" ]
      ++ lib.flatten (
        lib.mapAttrsToList (
          svc: value:
          (lib.optional (value.https != null)
            "${tailscale} serve --yes --service=svc:${svc} --https=443 http://localhost:${toString value.https}"
          )
          ++ (lib.mapAttrsToList (
            ext: int:
            "${tailscale} serve --yes --service=svc:${svc} --tcp=${ext} tcp://localhost:${toString int}"
          ) value.tcp)
          ++ [ "${tailscale} serve advertise svc:${svc}" ]
        ) cfg.services
      )
    )
  );
in
{
  options.my.services.tailscale-butler = {
    enable = lib.mkEnableOption "Whether to enable the Butler service";
    services = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = {
            https = lib.mkOption {
              type = lib.types.nullOr lib.types.int;
              default = null;
            };
            tcp = lib.mkOption {
              type = tcpPortsType;
              default = { };
              description = "TCP port(s) to expose: a port, list of ports (identity-mapped), or attrset mapping external port strings to internal ports.";
            };
          };
        }
      );
      default = { };
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = config.services.tailscale.enable;
        message = "tailscale must be enabled for tailscale butler to be enabled";
      }
    ]
    ++ lib.flatten (
      lib.mapAttrsToList (svc: value: [
        {
          assertion = lib.all isValidPortKey (lib.attrNames value.tcp);
          message = "tailscale-butler service '${svc}' has invalid external TCP port key(s): ${
            lib.concatStringsSep ", " (lib.filter (ext: !isValidPortKey ext) (lib.attrNames value.tcp))
          }";
        }
        {
          assertion = !(value.https != null && value.tcp ? "443");
          message = "tailscale-butler service '${svc}' cannot expose TCP port 443 when https is also enabled (both bind port 443)";
        }
      ]) cfg.services
    );

    systemd.services.tailscale-butler = {
      description = "Tailscale Butler";
      after = [
        "tailscaled.service"
        "tailscaled-autoconnect.service"
        "tailscaled-set.service"
      ];
      wants = [ "tailscaled.service" ];
      wantedBy = [ "multi-user.target" ];

      restartTriggers = [ script ];

      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = script;
      };
    };
  };
}
