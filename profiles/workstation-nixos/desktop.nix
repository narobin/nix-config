{ pkgs, ... }:
{
  programs.niri.enable = true;

  environment = {
    systemPackages = with pkgs; [
      xwayland-satellite
    ];

    etc."greetd/environments".text = ''
      niri-session
      fish
      zsh
    '';

    sessionVariables = {
      NIXOS_OZONE_WL = "1";
      GDK_BACKEND = "wayland";
      QT_QPA_PLATFORM = "wayland";
      SDL_VIDEODRIVER = "wayland";
      MOZ_ENABLE_WAYLAND = "1";
    };
  };

  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command =
          "${pkgs.tuigreet}/bin/tuigreet"
          + " --time"
          + " --time-format '%Y-%m-%d %H:%M'"
          + " --remember"
          + " --remember-session"
          + " --asterisks"
          + " --cmd niri-session";
        user = "greeter";
      };
    };
  };

  systemd = {
    services.greetd.serviceConfig.Type = "idle";
    user.services.niri.enableDefaultPath = false;
  };

}
