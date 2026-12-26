{
  config,
  lib,
  pkgs,
  ...
}:
let
  sshSignFallback = pkgs.writeShellApplication {
    name = "git-ssh-sign";
    runtimeInputs = [ pkgs.openssh ];
    text = ''
      if [ -z "''${SSH_AUTH_SOCK:-}" ] || [ ! -S "$SSH_AUTH_SOCK" ]; then
        agent=""
        while IFS=' ' read -r key value; do
          if [ "$key" = "identityagent" ]; then
            agent="$value"
            break
          fi
        done < <(ssh -G localhost 2>/dev/null)
        case "$agent" in
          "" | none | SSH_AUTH_SOCK) agent="" ;;
          "~/"*) agent="$HOME/''${agent#"~/"}" ;;
        esac
        if [ -n "$agent" ] && [ -S "$agent" ]; then
          export SSH_AUTH_SOCK="$agent"
        fi
      fi
      exec ssh-keygen "$@"
    '';
  };
in
{
  home = {
    file.".ssh/git-signing.pub".source = ./resources/git-signing.pub;
    packages = [ sshSignFallback ];
  };

  programs = {
    delta = {
      enable = true;
      enableGitIntegration = true;
    };

    git = {
      enable = true;

      settings = {
        user = {
          signingkey = "${config.home.homeDirectory}/.ssh/git-signing.pub";
        };

        gpg = {
          format = "ssh";
          ssh = {
            program = lib.mkDefault (lib.getExe sshSignFallback);
          };
        };

        core = {
          fsmonitor = true;
          untrackedCache = true;
        };

        color = {
          ui = "auto";
        };

        column = {
          ui = "auto";
        };

        push = {
          default = "simple";
          autoSetupRemote = true;
          followTags = true;
        };

        pull = {
          rebase = true;
        };

        fetch = {
          prune = true;
          pruneTags = true;
        };

        rebase = {
          autosquash = true;
          autostash = true;
          updateRefs = true;
          missingCommitsCheck = "error";
        };

        merge = {
          conflictStyle = "zdiff3";
          keepBackup = false;
        };

        diff = {
          algorithm = "histogram";
          renames = true;
          colorMoved = "plain";
          mnemonicPrefix = true;
        };

        grep = {
          patternType = "perl";
        };

        commit = {
          verbose = true;
          gpgsign = true;
        };

        rerere = {
          enabled = true;
          autoupdate = true;
        };

        help = {
          autocorrect = "prompt";
        };

        branch = {
          sort = "-committerdate";
        };

        tag = {
          sort = "version:refname";
        };

        log = {
          date = "iso";
        };

        feature = {
          experimental = true;
        };

        transfer = {
          fsckObjects = true;
        };

        #       init = {
        #         defaultBackend = "files";
        #         defaultBranch = "master";
        #       };
        #
        #       clone = {
        #         defaultBackend = "files";
        #       };
      };
    };
  };
}
