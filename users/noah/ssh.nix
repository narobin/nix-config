{
  pkgs,
  lib,
  config,
  ...
}:
let
  onePasswordPath =
    if pkgs.stdenv.hostPlatform.isDarwin then
      "${config.home.homeDirectory}/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
    else
      "${config.home.homeDirectory}/.1password/agent.sock";
in
{
  home.file.".ssh/github.pub".source = ./resources/github.pub;
  home.file.".ssh/remote-access.pub".source = ./resources/remote-access.pub;

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    settings = {
      "github.com" = lib.hm.dag.entryBefore [ "*.aegean-penny.ts.net" ] {
        User = "git";
        IdentitiesOnly = "yes";
        IdentityFile = "~/.ssh/github.pub";
      };

      "*.aegean-penny.ts.net" = lib.hm.dag.entryBefore [ "local-1password-agent" ] {
        IdentitiesOnly = "yes";
        IdentityFile = "~/.ssh/remote-access.pub";
      };

      "local-1password-agent" = {
        header = ''Match host * exec "/bin/sh -c 'test ''${#SSH_CONNECTION} -eq 0'"'';
        IdentityAgent = ''"${onePasswordPath}"'';
      };
    };
  };

  programs.fish.interactiveShellInit = ''
    if test -z "$SSH_CONNECTION"; and test -S "${onePasswordPath}"
      set -gx SSH_AUTH_SOCK "${onePasswordPath}"
    end
  '';
}
