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
    direnv = {
      enable = true;
      nix-direnv.enable = true;
      enableZshIntegration = true;
      enableFishIntegration = true;
    };

    devenv = {
      enable = true;
      enableFishIntegration = true;
    };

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
        set -g fish_greeting

        fish_vi_key_bindings
      '';

      plugins = [ ];

      functions.masked-login = {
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

    zoxide = {
      enable = true;
      enableFishIntegration = true;
      enableZshIntegration = true;
    };

    fd.enable = true;
    bat.enable = true;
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
      settings.vim_keys = true;
    };
    tealdeer.enable = true;
    nh.enable = true;

    zellij.enable = true;
  };

}
