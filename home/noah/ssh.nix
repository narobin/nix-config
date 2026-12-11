{
  pkgs,
  lib,
  config,
  ...
}:
let
  onePasswordPath =
    if pkgs.stdenv.hostPlatform.isDarwin then
      "\"${config.home.homeDirectory}/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock\""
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
        IdentityFile = "~/.ssh/github.pub";
      };

      "*.aegean-penny.ts.net" = lib.hm.dag.entryBefore [ "local-1password-agent" ] {
        IdentitiesOnly = "yes";
        IdentityFile = "~/.ssh/remote-access.pub";
      };

      "local-1password-agent" = lib.hm.dag.entryBefore [ "*" ] {
        header = ''Match host * exec "/bin/sh -c 'test ''${#SSH_CONNECTION} -eq 0'"'';
        IdentityAgent = ''"${onePasswordPath}"'';
      };

      "*" = {
        IdentityAgent = "$SSH_1P_SOCK";

        ServerAliveInterval = 60;
        ServerAliveCountMax = 3;
        TCPKeepAlive = "yes";

        HashKnownHosts = "yes";
        UpdateHostKeys = "yes";
        StrictHostKeyChecking = "accept-new";
        HostKeyAlgorithms = "ssh-ed25519,ssh-ed25519-cert-v01@openssh.com,rsa-sha2-512,rsa-sha2-256";
        KexAlgorithms = "sntrup761x25519-sha512@openssh.com,curve25519-sha256,curve25519-sha256@libssh.org,diffie-hellman-group18-sha512,diffie-hellman-group-exchange-sha256,diffie-hellman-group16-sha512";
        MACs = "hmac-sha2-512-etm@openssh.com,hmac-sha2-256-etm@openssh.com,umac-128-etm@openssh.com";
        Ciphers = "chacha20-poly1305@openssh.com,aes256-gcm@openssh.com,aes256-ctr";
      };
    };
  };

  programs.fish.interactiveShellInit = ''
    if test -z "$SSH_CONNECTION"; and test -S "${onePasswordPath}"
      set -gx SSH_AUTH_SOCK "${onePasswordPath}"
    end
  '';
}
