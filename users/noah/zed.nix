{ osConfig, lib, ... }:
# let
#   orangeDomain = "orange.aegean-penny.ts.net";
# in
lib.mkIf osConfig.my.profiles.core.enableGui {
  programs.zed-editor = {
    enable = true;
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
      ssh_connections =
        lib.optional (osConfig.my.hosts ? vrrr && osConfig.my.hosts.vrrr.tailnetFqdn != null)
          {
            host = osConfig.my.hosts.vrrr.tailnetFqdn;
            nickname = "vrrr";
          };
      disable_ai = true;
      # base_keymap = "VSCode";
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
      #   edit_predictions = {
      #     provider = "open_ai_compatible_api";
      #     mode = "subtle";
      #     open_ai_compatible_api = {
      #       api_url = "https://${orangeDomain}/v1/completions";
      #       model = "next-edit";
      #       prompt_format = "sweep";
      #       max_output_tokens = 256;
      #       prediction_debounce = 350;
      #     };
      #   };
      #   language_models = {
      #     openai_compatible = {
      #       llama-swap = {
      #         api_url = "https://${orangeDomain}/v1";
      #         available_models = [
      #           {
      #             name = "code-light";
      #             display_name = "Code Light";
      #             max_tokens = 12288;
      #             max_output_tokens = 2048;
      #             capabilities = {
      #               tools = true;
      #               images = false;
      #               parallel_tool_calls = false;
      #               prompt_cache_key = false;
      #               chat_completions = true;
      #               interleaved_reasoning = false;
      #               max_tokens_parameter = true;
      #             };
      #           }
      #         ];
      #       };
      #     };
      #   };
      #   context_servers = {
      #     kagi = {
      #       url = "https://mcp.kagi.com/mcp";
      #     };
      #   };
      #   agent = {
      #     default_model = {
      #       provider = "llama-swap";
      #       model = "code-light";
      #     };
      #     default_profile = "plan";
      #     auto_compact = {
      #       enabled = true;
      #       threshold = "80%";
      #     };
      #     profiles = {
      #       plan = {
      #         name = "Plan";
      #         tool_permissions = {
      #           default = "confirm";
      #           tools = {
      #             read_file = {
      #               default = "allow";
      #             };
      #             list_directory = {
      #               default = "allow";
      #             };
      #             find_path = {
      #               default = "allow";
      #             };
      #             grep = {
      #               default = "allow";
      #             };
      #             diagnostics = {
      #               default = "allow";
      #             };
      #             "mcp:kagi:kagi_search" = {
      #               default = "allow";
      #             };
      #             "mcp:kagi:kagi_summarize" = {
      #               default = "allow";
      #             };
      #           };
      #         };
      #         tools = {
      #           read_file = true;
      #           list_directory = true;
      #           find_path = true;
      #           grep = true;
      #           diagnostics = true;
      #           fetch = true;
      #           spawn_agent = true;
      #           edit_file = false;
      #           write_file = false;
      #           delete_path = false;
      #           move_path = false;
      #           create_directory = false;
      #           copy_path = false;
      #           terminal = false;
      #         };
      #       };
      #     };
      #   };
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
