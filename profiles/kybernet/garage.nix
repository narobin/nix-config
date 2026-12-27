{
  pkgs,
  config,
  lib,
  ...
}:
{
  sops.secrets."garage/rpc_secret" = {
    sopsFile = ./secrets.yaml;
  };

  fileSystems."/var/lib/private/garage-data" = {
    device = "/srv/garage/data";
    fsType = "none";
    options = [ "bind" ];
    depends = [ "/srv" ];
  };

  services.garage = {
    enable = true;
    package = pkgs.garage_2;

    settings = {
      replication_factor = 1;
      db_engine = "lmdb";
      metadata_dir = "/var/lib/garage/meta";
      data_dir = "/var/lib/garage-data";

      rpc_bind_addr = "127.0.0.1:3901";
      rpc_public_addr = "127.0.0.1:3901";

      rpc_secret_file = "/run/credentials/garage.service/rpc_secret";
      # Required because Garage's mode check rejects systemd LoadCredential's 0440/0444 permissions.
      allow_world_readable_secrets = true;

      s3_api = {
        s3_region = "homelab";
        api_bind_addr = "127.0.0.1:3900";
        root_domain = ".s3.internal";
      };
    };
  };

  systemd.services.garage = {
    unitConfig.RequiresMountsFor = [ "/var/lib/private/garage-data" ];
    serviceConfig = {
      StateDirectory = lib.mkForce "garage garage-data";
      LoadCredential = "rpc_secret:${config.sops.secrets."garage/rpc_secret".path}";
    };
  };
}
