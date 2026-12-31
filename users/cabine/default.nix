_: {
  my.users.users.cabine = {
    isPrimary = true;
    name = "Zach Rice";
    uid = 1001;
    home.common = [
      ./git.nix
      ./shell.nix
    ];
    idm = {
      mailAddresses = [ "zacharydavidrice@gmail.com" ];
      groups = [
        "tailnet_users"
        "immich_users"
        "forgejo_users"
        "vaultwarden_users"
        "miniflux_users"
        "matrix_users"
        "stalwart_users"
        "stalwart_kybermen"
      ];
    };
  };
}
