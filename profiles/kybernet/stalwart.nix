{ pkgs, config, ... }:
let
  cfg = config.my.profiles.kybernet;
in
{
  sops.secrets."stalwart/admin-password" = {
    sopsFile = ./secrets.yaml;
    user = "stalwart";
  };

  services = {
    stalwart = {
      enable = true;
      package = pkgs.stalwart_1;
      url = "https://mail.${cfg.baseDomain}/";
      admin = {
        enable = true;
        username = "admin";
      };
      credentials = {
        admin = config.sops.secrets."stalwart/admin-password".path;
      };
      stateVersion = "26.11";
      settings = {
        "@type" = "FoundationDb";
        cluster = {
          path = "/etc/foundationdb/fdb.cluster";
        };
      };
      provision = {

      };
    };

    kanidm.provision = { };
  };
}
