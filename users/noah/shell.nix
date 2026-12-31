{
  pkgs,
  lib,
  config,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isLinux isDarwin;
in
{
  home.sessionVariables = {
    EDITOR = lib.mkForce "nvim";
    VISUAL = lib.mkForce "nvim";
    PAGER = "moor";
    SOPS_AGE_KEY_FILE = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
  };

  home.shell.enableFishIntegration = true;

  programs = {

    zsh = {
      enable = true;
      initContent = ''
        if [[ $- == *i* ]] \
          && [ -z "$ZSH_EXECUTION_STRING" ] \
          && [[ "$(ps -p $PPID -o comm=)" != *fish* ]]
        then
          exec ${lib.getExe pkgs.fish} --login
        fi
      '';
    };

    fish = {
      enable = true;

      shellAbbrs = {
        zed = "zeditor .";
        gamend = "git commit -a --amend --no-edit";
        allow = "devenv allow && direnv allow";
        devinit = "devenv init --include-envrc";
      }
      // lib.optionalAttrs isLinux {
        rebuild = "sudo nixos-rebuild switch --flake .#";
        rrebuild = "sudo nixos-rebuild switch --flake github:narobin/nix-config# --refresh";
        copy = "wl-copy";
      }
      // lib.optionalAttrs isDarwin {
        rebuild = "sudo darwin-rebuild switch --flake .#";
        rrebuild = "sudo darwin-rebuild switch --flake github:narobin/nix-config# --refresh";
        copy = "pbcopy";
      };

      shellAliases = {
        vi = "nvim";
        vim = "nvim";
      };

      interactiveShellInit = ''
        fish_vi_key_bindings
      '';

      plugins = [ ];

      functions = {
        fish_greeting = {
          description = "Display fastfetch system summary on interactive shell startup";
          body = ''
            if status is-interactive; and command -q fastfetch
              fastfetch
            end
          '';
        };
        masked-login = {
          description = "Create a Stalwart masked email and save a new 1Password login";
          argumentNames = [
            "domain"
            "title"
            "prefix"
          ];
          body = ''
              set -l token_ref "op://Private/Stalwart Masked Email/credential"

              if test -z "$domain"
                  echo "Usage: masked-login <domain-or-url> [title] [email-prefix]" >&2
                  return 1
              end

              set -l url "$domain"
              if not string match -qr '^https?://' -- "$url"
                  set url "https://$url"
              end
              if test -z "$title"
                  set title (string replace -r '^https?://' "" -- "$url" | string replace -r '/.*$' "")
              end

              set -l token (op read "$token_ref")
              or return 1

              set -l session (curl -sfS \
                  -H "Authorization: Bearer $token" \
                  "https://mail.internal/jmap/session" | string collect)
              or return 1

              set -l api_url (printf '%s' "$session" | jq -er '.apiUrl')
              or return 1
              set -l account_id (printf '%s' "$session" | jq -er '.primaryAccounts["urn:stalwart:jmap"] // .primaryAccounts["urn:ietf:params:jmap:mail"]')
              or return 1

            set -l create_obj (jq -cn \
                --arg desc "$title" \
                --arg for_domain "$url" \
                --arg prefix "$prefix" '
                {
                  description: $desc,
                  forDomain: $for_domain,
                  enable: true
                } + (if $prefix != "" then { emailPrefix: $prefix } else {} end)
            ')

              set -l payload (jq -cn \
                  --arg account_id "$account_id" \
                  --argjson obj "$create_obj" '
                  {
                    using: ["urn:ietf:params:jmap:core", "urn:stalwart:jmap"],
                    methodCalls: [
                      ["x:MaskedEmail/set", { accountId: $account_id, create: { new1: $obj } }, "c1"]
                    ]
                  }
              ')

              set -l resp (curl -sfS -X POST \
                  -H "Authorization: Bearer $token" \
                  -H "Content-Type: application/json" \
                  --data "$payload" \
                  "$api_url" | string collect)
              or return 1

              set -l email (printf '%s' "$resp" | jq -er '.methodResponses[0][1].created.new1.email')
              if test $status -ne 0 -o -z "$email"
                  echo "Failed to create masked email:" >&2
                  printf '%s\n' "$resp" | jq . >&2
                  return 1
              end

              op item create \
                  --category=login \
                  --title="$title" \
                  --url="$url" \
                  --generate-password \
                  "username=$email"
              or begin
                  echo "Masked email created ($email), but 1Password item creation failed." >&2
                  return 1
              end

              echo "Created $title -> $email"
          '';
        };
      };
    };

    zoxide = {
      enable = true;
      enableFishIntegration = true;
      enableZshIntegration = true;
    };

    fd.enable = true;
    bat = {
      enable = true;
      config = {
        theme = "auto";
        theme-dark = "gruvbox-dark";
        theme-light = "gruvbox-light";
      };
    };
    eza = {
      enable = true;
      enableFishIntegration = true;
      enableZshIntegration = true;
    };
    fzf = {
      enable = true;
      enableFishIntegration = true;
      enableZshIntegration = true;
    };
    btop = {
      enable = true;
      settings = {
        vim_keys = true;
        color_theme = "gruvbox_dark_v2";
      };
    };
    fastfetch = {
      enable = true;
      settings = {
        logo = {
          type = "small";
          padding = {
            top = 1;
            right = 2;
          };
        };
        display = {
          separator = "  ";
          color = {
            keys = "yellow";
            title = "green";
          };
          bar = {
            char = {
              elapsed = "■";
              total = "·";
            };
            width = 10;
          };
        };
        modules = [
          "title"
          "separator"
          "os"
          "host"
          "kernel"
          "uptime"
          "shell"
          "terminal"
          "cpu"
          {
            type = "memory";
            format = "{1} / {2} ({3})";
          }
          {
            type = "disk";
            folders = "/";
            format = "{1} / {2} ({3})";
          }
          {
            type = "localip";
            compact = true;
            format = "{ipv4} ({ifname})";
          }
          "break"
          {
            type = "colors";
            symbol = "circle";
          }
        ];
      };
    };
    tealdeer.enable = true;
    nh.enable = true;

    zellij = {
      enable = true;
      settings = {
        default_shell = "fish";
        default_mode = "locked";
        default_layout = "compact";
        show_startup_tips = false;
        show_release_notes = false;
        copy_on_select = true;
        scroll_buffer_size = 50000;
        nested_session_handling = "ask";
        on_quit = "ask_detach";
        on_force_close = "detach";
        theme_dark = "gruvbox-dark";
        theme_light = "gruvbox-light";
        keybinds._props.preset = "unlock-first";
        ui.pane_frames = {
          rounded_corners = true;
          hide_session_name = true;
        };
      };
    };
  };

}
