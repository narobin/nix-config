{
  lib,
  config,
  pkgs,
  ...
}:
{
  options.my.services.remote-desktop = {
    enable = lib.mkEnableOption "remote-desktop";
    user = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
    };
  };

  config =
    let
      cfg = config.my.services.remote-desktop;
      inherit (config.my.profiles.core) renderDevice;
      useNvidia = config.my.hardware.gpu.nvidia.enable;

      sunshinePkg =
        if useNvidia then
          pkgs.sunshine.override {
            cudaSupport = true;
            cudaPackages = pkgs.cudaPackages_12;
          }
        else
          pkgs.sunshine;

      sunshinePrepCmd = pkgs.writeShellScript "sunshine-prep" ''
        exec ${pkgs.wlr-randr}/bin/wlr-randr \
          --output HEADLESS-1 \
          --custom-mode "''${SUNSHINE_CLIENT_WIDTH}x''${SUNSHINE_CLIENT_HEIGHT}@''${SUNSHINE_CLIENT_FPS}Hz" \
          --scale 1
      '';

      sunshineConf = pkgs.writeText "sunshine-headless.conf" ''
        capture = wlr
        ${lib.optionalString useNvidia ''
          encoder = nvenc
          nvenc_preset = 1
        ''}adapter_name = ${renderDevice}
        origin_web_ui_allowed = pc
        upnp = disabled
        system_tray = disabled
        global_prep_cmd = [{"do":"${sunshinePrepCmd}","undo":""}]
      '';

      # Creates /nix/store/<hash>-menu.xml/menu.xml and evaluates to the parent directory
      labwcConfigDir = pkgs.linkFarm "labwc-headless-config" {
        "rc.xml" = pkgs.writeText "rc.xml" ''
          <?xml version="1.0" encoding="UTF-8"?>
          <labwc_config>
            <libinput>
              <device category="default">
                <sendEventsMode>no</sendEventsMode>
              </device>
              <device category="libvirtualhid Keyboard">
                <sendEventsMode>yes</sendEventsMode>
              </device>
              <device category="libvirtualhid Mouse">
                <sendEventsMode>yes</sendEventsMode>
              </device>
              <device category="libvirtualhid Mouse (Absolute)">
                <sendEventsMode>yes</sendEventsMode>
              </device>
              <device category="libvirtualhid Touchscreen">
                <sendEventsMode>yes</sendEventsMode>
              </device>
              <device category="libvirtualhid Pen Tablet">
                <sendEventsMode>yes</sendEventsMode>
              </device>
            </libinput>
          </labwc_config>
        '';
        "menu.xml" = pkgs.writeText "menu.xml" ''
          <?xml version="1.0" encoding="UTF-8"?>
          <openbox_menu>
            <menu id="root-menu" label="Headless CAD">
              <item label="Terminal (Ghostty)">
                <action name="Execute" command="${pkgs.ghostty}/bin/ghostty --gtk-single-instance=false" />
              </item>
              <item label="Exit Remote Session">
                <action name="Exit" />
              </item>
            </menu>
          </openbox_menu>
        '';
      };

      labwcStartup = pkgs.writeShellScript "labwc-headless-startup" ''
        ${pkgs.wlr-randr}/bin/wlr-randr --output HEADLESS-1 --custom-mode 2560x1600@60Hz --scale 1 &
        ${pkgs.swaybg}/bin/swaybg -c '#243b55' &
        exec ${sunshinePkg}/bin/sunshine ${sunshineConf}
      '';
    in
    lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.user != null;
          message = "services.remote-desktop.user must be set when remote-desktop is enabled";
        }
        {
          assertion = config.hardware.graphics.enable;
          message = "graphics must be enabled when remote-desktop is enabled";
        }
        {
          assertion = renderDevice != null;
          message = "my.profiles.core.renderDevice must be set when remote-desktop is enabled";
        }
      ];

      programs.labwc.enable = true;

      hardware.uinput.enable = true;
      services.udev.packages = [ pkgs.sunshine ];

      users.users.${cfg.user} = {
        linger = true;
        extraGroups = [
          "video"
          "render"
          "uinput"
          "input"
        ];
        packages = with pkgs; [
          openrocket
          freecad
          openfoam
          calculix-ccx
          paraview
          gmsh
        ];
      };

      networking.firewall.interfaces."tailscale0" = {
        allowedTCPPortRanges = [
          {
            from = 47984;
            to = 47990;
          }
        ];
        allowedUDPPorts = [
          47998
          47999
          48000
          48002
          48010
        ];
      };

      systemd.user.services.headless-cad = {
        description = "Headless Wayland Compositor (labwc + Sunshine)";
        path = with pkgs; [
          labwc
          sunshinePkg
          wlr-randr
          "/run/current-system/sw"
          "/etc/profiles/per-user/${cfg.user}"
          "/run/wrappers"
        ];

        environment = {
          WLR_BACKENDS = "headless,libinput";
          WLR_LIBINPUT_NO_DEVICES = "1";
          WLR_RENDER_DRM_DEVICE = renderDevice;
          LIBSEAT_BACKEND = "noop";

          LD_LIBRARY_PATH = "/run/opengl-driver/lib";
          XDG_DATA_DIRS = "/run/opengl-driver/share:/run/current-system/sw/share:/etc/profiles/per-user/${cfg.user}/share";
        }
        // lib.optionalAttrs useNvidia {
          __EGL_VENDOR_LIBRARY_DIRS = "/run/opengl-driver/share/glvnd/egl_vendor.d";
          __GLX_VENDOR_LIBRARY_NAME = "nvidia";
        };

        serviceConfig = {
          Type = "simple";
          ExecStart = "${pkgs.labwc}/bin/labwc -C ${labwcConfigDir} -s ${labwcStartup}";
          Restart = "on-failure";
          RestartSec = 2;
        };
      };
    };
}
