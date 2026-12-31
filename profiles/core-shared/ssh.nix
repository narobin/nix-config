{
  lib,
  pkgs,
  options,
  config,
  ...
}:
let
  allowedKexAlgorithms = [
    "mlkem768x25519-sha256"
    "sntrup761x25519-sha512"
    "sntrup761x25519-sha512@openssh.com"
    "curve25519-sha256"
    "curve25519-sha256@libssh.org"
  ];
  allowedHostKeyAlgorithms = [
    "ssh-ed25519"
    "ssh-ed25519-cert-v01@openssh.com"
  ];
  allowedPublicKeyAlgorithms = [
    "ssh-ed25519"
    "ssh-ed25519-cert-v01@openssh.com"
    "sk-ssh-ed25519@openssh.com"
    "sk-ssh-ed25519-cert-v01@openssh.com"
  ];
  allowedCASignatureAlgorithms = [
    "ssh-ed25519"
    "sk-ssh-ed25519@openssh.com"
  ];
  allowedCiphers = [
    "chacha20-poly1305@openssh.com"
    "aes256-gcm@openssh.com"
    "aes128-gcm@openssh.com"
  ];
  allowedMACS = [
    "hmac-sha2-512-etm@openssh.com"
    "hmac-sha2-256-etm@openssh.com"
  ];
  allowedUsers = lib.attrNames (lib.filterAttrs (_: inst: inst.enable) config.my.users.users);
  inherit (config.my.network) tailnetDomain;
  inherit (pkgs.stdenv.hostPlatform) isLinux isDarwin;
  joinStr = list: lib.strings.concatStringsSep "," list;
  sshBanner = pkgs.writeText "ssh-banner" ''
    ====================================================================
     WARNING: AUTHORIZED ACCESS ONLY - KYBERNET DEVICE
    ====================================================================
     This system is a private Kybernet device. Unauthorized access,
     probing, or use is strictly prohibited. All connections and
     activity may be monitored, logged, and audited. Disconnect
     immediately if you are not an authorized user.
    ====================================================================
  '';
in
{
  config = lib.mkMerge [
    {
      programs.ssh.extraConfig = ''
        Host *
          ServerAliveInterval 60
          ServerAliveCountMax 3
          TCPKeepAlive yes
          HashKnownHosts yes
          UpdateHostKeys yes
          StrictHostKeyChecking accept-new
          KexAlgorithms ${joinStr allowedKexAlgorithms}
          HostKeyAlgorithms ${joinStr allowedHostKeyAlgorithms}
          PubkeyAcceptedAlgorithms ${joinStr allowedPublicKeyAlgorithms}
          HostbasedAcceptedAlgorithms ${joinStr allowedPublicKeyAlgorithms}
          CASignatureAlgorithms ${joinStr allowedCASignatureAlgorithms}
          Ciphers ${joinStr allowedCiphers}
          MACs ${joinStr allowedMACS}
          SendEnv COLORTERM
      ''
      + lib.optionalString (tailnetDomain != null) ''

        Host *.${tailnetDomain}
          ForwardAgent yes
      ''
      + ''

        Host *
      ''
      + lib.optionalString (tailnetDomain != null) ''
        CanonicalizeHostname yes
        CanonicalDomains ${tailnetDomain}
        CanonicalizeMaxDots 0
      ''
      + ''
        ControlMaster auto
        ControlPath ~/.ssh/cm-%C
        ControlPersist 10m
      '';

      services.openssh = {
        enable = true;
        hostKeys = [
          {
            type = "ed25519";
            path = "/etc/ssh/ssh_host_ed25519_key";
          }
        ];
      }
      // lib.optionalAttrs isLinux {
        openFirewall = false;
        settings = {
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = false;
          PermitRootLogin = "no";
          AllowUsers = allowedUsers;
          MaxAuthTries = 3;
          X11Forwarding = false;
          UseDns = false;
          StreamLocalBindUnlink = true;
          LoginGraceTime = 30;
          AllowTcpForwarding = true;
          PermitTunnel = "no";
          GatewayPorts = "no";
          ClientAliveInterval = 300;
          ClientAliveCountMax = 2;
          LogLevel = "VERBOSE";
          Banner = "${sshBanner}";
          AcceptEnv = [
            "LANG"
            "LC_*"
            "COLORTERM"
          ];
          KexAlgorithms = allowedKexAlgorithms;
          Ciphers = allowedCiphers;
          Macs = allowedMACS;

          HostKeyAlgorithms = joinStr allowedHostKeyAlgorithms;
          PubkeyAcceptedAlgorithms = joinStr allowedPublicKeyAlgorithms;
          CASignatureAlgorithms = joinStr allowedCASignatureAlgorithms;
        };
      }
      // lib.optionalAttrs isDarwin {
        extraConfig = ''
          PasswordAuthentication no
          KbdInteractiveAuthentication no
          PermitRootLogin no
          AllowUsers ${lib.concatStringsSep " " allowedUsers}
          MaxAuthTries 3
          X11Forwarding no
          UseDNS no
          StreamLocalBindUnlink yes
          LoginGraceTime 30
          AllowTcpForwarding yes
          PermitTunnel no
          GatewayPorts no
          ClientAliveInterval 300
          ClientAliveCountMax 2
          LogLevel VERBOSE
          Banner ${sshBanner}
          AcceptEnv LANG LC_* COLORTERM
          KexAlgorithms ${joinStr allowedKexAlgorithms}
          HostKeyAlgorithms ${joinStr allowedHostKeyAlgorithms}
          PubkeyAcceptedAlgorithms ${joinStr allowedPublicKeyAlgorithms}
          CASignatureAlgorithms ${joinStr allowedCASignatureAlgorithms}
          Ciphers ${joinStr allowedCiphers}
          MACs ${joinStr allowedMACS}
        '';
      };
    }

    (lib.optionalAttrs (options ? services.fail2ban) {
      services.fail2ban = {
        enable = true;
        maxretry = 5;
        bantime = "1h";
        bantime-increment = {
          enable = true;
          maxtime = "1w";
        };
      };
    })

    (lib.optionalAttrs (options ? networking.firewall) {
      networking.firewall.interfaces.tailscale0.allowedTCPPorts = config.services.openssh.ports;
    })
  ];
}
