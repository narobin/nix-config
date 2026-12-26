{
  config,
  lib,
  pkgs,
  ...
}:
let
  tomlFormat = pkgs.formats.toml { };
  onePasswordPath =
    if pkgs.stdenv.hostPlatform.isDarwin then
      "${config.home.homeDirectory}/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
    else
      "${config.home.homeDirectory}/.1password/agent.sock";
  sshSignPath =
    if pkgs.stdenv.hostPlatform.isDarwin then
      "${pkgs._1password-gui}/Applications/1Password.app/Contents/MacOS/op-ssh-sign"
    else
      "${pkgs._1password-gui}/share/1password/op-ssh-sign";
  sshSign1Password = pkgs.writeShellApplication {
    name = "git-ssh-sign-1password";
    text = ''
      if [ -z "''${SSH_CONNECTION:-}" ] && [ -S "${onePasswordPath}" ]; then
        exec "${sshSignPath}" "$@"
      fi
      exec "${config.home.profileDirectory}/bin/git-ssh-sign" "$@"
    '';
  };
in
{
  xdg.configFile."1Password/ssh/agent.toml".source = tomlFormat.generate "agent.toml" {
    ssh-keys = [
      { account = "Robinson"; }
    ];
  };

  programs = {
    git.settings.gpg.ssh.program = lib.getExe sshSign1Password;

    ssh.settings."local-1password-agent" = {
      header = ''Match host * exec "/bin/sh -c 'test ''${#SSH_CONNECTION} -eq 0'"'';
      IdentityAgent = ''"${onePasswordPath}"'';
    };

    zsh.envExtra = ''
      if [ -z "''${SSH_CONNECTION:-}" ] && [ -S "${onePasswordPath}" ]; then
        export SSH_AUTH_SOCK="${onePasswordPath}"
      fi
    '';
  };
}
