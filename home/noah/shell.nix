{
  pkgs,
  lib,
  config,
  ...
}:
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
      enableFishIntegration = false;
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
        drs = "sudo darwin-rebuild switch --flake .#";
        nrs = "sudo nixos-rebuild switch --flake github:narobin/nix-config# --refresh";
        "nrs." = "sudo nixos-rebuild switch --flake .#";
        zed = "zeditor .";
        gamend = "git commit -a --amend --no-edit";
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
    };

    zoxide = {
      enable = true;
      enableFishIntegration = true;
      enableZshIntegration = true;
    };
  };
}
