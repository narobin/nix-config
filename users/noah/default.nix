{ config, pkgs, ... }:
{
  sops.secrets."noah/hashed_password" = {
    sopsFile = ./secrets.yaml;
    neededForUsers = true;
  };

  my.users.users.noah = {
    isAdmin = true;
    isPrimary = true;
    extraGroups = [ "networkmanager" ];
    name = "Noah Robinson";
    uid = 1000;
    darwinUid = 501;
    hashedPasswordFile = config.sops.secrets."noah/hashed_password".path;
    sshKeyFiles = [
      ./resources/remote-access.pub
    ];
    packages = with pkgs; [
      sops
      age
      yq-go
      step-cli
      doggo
      trippy
      dust
      duf
      tree
      hyperfine
      sd
      procs
      nvd
      nix-tree
      nix-output-monitor
    ];
    home = {
      common = [
        ./git.nix
        ./shell.nix
        ./ssh.nix
        ./neovim.nix
      ];
      gui = [
        ./obsidian.nix
        ./zed.nix
        ./ghostty.nix
        ./matrix.nix
        ./1password.nix
        ./devenv.nix
      ];
      linuxGui = [
        ./chromium.nix
        ./niri.nix
      ];
    };
    syncthing = {
      enable = true;
      devices = {
        codifier.id = "DLZHM6Z-EMWTNOC-JRLWXLI-BWCIXMI-4DUWX5R-LGTOAIB-UXSXNSS-U6DXCQA";
        vrrr.id = "FTB6SPN-TBSPVV5-ZALDWMR-QP52SJE-SJJNW5D-4TI7LBT-4POVVH2-OV237QA";
        vox.id = "MBEJNTC-T54UBTA-E5HA4TD-RVNVVZJ-WU4T5YN-NOLX52Z-U4BLBL3-457AHAH";
      };
      folders = {
        shared = {
          path = "~/Shared";
          devices = [
            "codifier"
            "vrrr"
            "vox"
          ];
        };
        coppermind = {
          path = "~/coppermind";
          devices = [
            "codifier"
            "vrrr"
            "vox"
          ];
        };
      };
    };
    idm = {
      mailAddresses = [
        "noah@narobin.com"
        "noah@kyber.land"
      ];
      groups = [
        "tailnet_users"
        "idm_people_on_boarding"
        "immich_admins"
        "forgejo_admins"
        "vaultwarden_users"
        "miniflux_users"
        "matrix_users"
        "stalwart_users"
        "stalwart_family"
        "stalwart_ops"
        "stalwart_kybermen"
        "stalwart_admins"
      ];
    };
  };
}
