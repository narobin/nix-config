{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.services.tailscale-butler;
  script = pkgs.writeShellScript "Butler" (
    lib.concatStringsSep "\n" (
      [ "${lib.getExe config.services.tailscale.package} serve reset" ]
      ++ lib.flatten (
        lib.mapAttrsToList (
          svc: value:
          (lib.optional (value.https != null)
            "${lib.getExe config.services.tailscale.package} serve --yes --service=svc:${svc} --https=443 http://localhost:${toString value.https}"
          )
          ++ (lib.optional (value.tcp != null)
            "${lib.getExe config.services.tailscale.package} serve --yes --service=svc:${svc} --tcp=${toString value.tcp} tcp://localhost:${toString value.tcp}"
          )
          ++ [ "${lib.getExe config.services.tailscale.package} serve advertise svc:${svc}" ]
        ) cfg.services
      )
    )
  );
in
{
  # TODO: allow multiple TCP ports per service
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
              type = lib.types.nullOr lib.types.int;
              default = null;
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
    ];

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
