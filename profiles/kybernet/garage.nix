{ pkgs, config, ... }:
{
  sops.secrets."garage/rpc_secret" = {
    sopsFile = ./secrets.yaml;
  };

  services.garage = {
    enable = true;
    package = pkgs.garage_2;

    settings = {
      replication_factor = 1;
      db_engine = "lmbdb";
      metadata_dir = "/var/lib/garage/meta";
      data_dir = "/srv/garage/data";

      rpc_bind_addr = "127.0.0.1:3901";
      rpc_public_addr = "127.0.0.1:3901";

      rpc_secret_file = "/run/credentials/garage.service/rpc_secret";
      allow_world_readable_secrets = true;

      s3_api = {
        s3_region = "homelab";
        api_bind_addr = "127.0.0.1:3900";
        root_domain = ".s3.internal";
      };
    };
  };

  systemd.services.garage.serviceConfig.LoadCredential = "rpc_secret:${
    config.sops.secrets."garage/rpc_secret".path
  }";
}
