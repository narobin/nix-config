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
    };

    zoxide = {
      enable = true;
      enableFishIntegration = true;
      enableZshIntegration = true;
    };

    zellij.enable = true;
  };

}
