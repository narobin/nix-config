{ osConfig, ... }:
{
  programs.zed-editor = {
    enable = osConfig.my.profiles.core.enableGui;
    extensions = [
      "html"
      "nix"
      "kdl"
      "toml"
      "typst"
      "astro"
    ];

    mutableUserSettings = false;
    mutableUserKeymaps = false;

    userSettings = {
      auto_update = false;
      diff_view_style = "split";
      cli_default_open_behavior = "new_window";
      ensure_final_newline_on_save = true;
      format_on_save = "on";
      autosave = {
        after_delay.milliseconds = 1000;
      };
      project_panel = {
        dock = "left";
      };
      ssh_connections = [
        {
          host = "vrrr.aegean-penny.ts.net";
          nickname = "vrrr";
        }
      ];
      disable_ai = true;
      base_keymap = "VSCode";
      vim_mode = true;
      telemetry = {
        diagnostics = false;
        metrics = false;
      };
      ui_font_size = 16;
      theme = {
        mode = "system";
        light = "Gruvbox Light";
        dark = "Gruvbox Dark";
      };
      load_direnv = "shell_hook";
      languages = {
        Nix = {
          tab_size = 2;
          language_servers = [
            "nixd"
            "!nil"
          ];
          formatter = {
            external = {
              command = "nixfmt";
              options = [
                "--quiet"
                "--"
              ];
            };
          };
        };
      };
    };
    userKeymaps = [
      {
        unbind = {
          "cmd-o" = "workspace::Open";
        };
      }
      {
        context = "Workspace";
        bindings = {
          "cmd-o" = "file_finder::Toggle";
          "cmd-shift-o" = "projects::OpenRecent";
          "cmd-p" = "command_palette::Toggle";
        };
      }
    ];
  };
}
