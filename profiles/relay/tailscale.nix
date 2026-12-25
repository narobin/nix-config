{ config, ... }:
{
  sops.secrets."astropath/tailscale-auth-key" = {
    sopsFile = ./secrets.yaml;
  };

  my.services.tailscale = {
    enable = true;
    authKeyFile = config.sops.secrets."astropath/tailscale-auth-key".path;
  };
}
