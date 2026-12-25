{ config, ... }:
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
    homeImports = [
      ./git.nix
      ./shell.nix
      ./obsidian.nix
      ./zed.nix
      ./ghostty.nix
      ./ssh.nix
      ./chromium.nix
      ./1password.nix
      ./neovim.nix
      ./niri.nix
      ./matrix.nix
      ./syncthing.nix
    ];
    idm = {
      mailAddresses = [ "noah@narobin.com" ];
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
