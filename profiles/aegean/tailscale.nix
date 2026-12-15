{ config, ... }:
{
  sops.secrets = {
    "vrrr/tailscale-key" = {
      sopsFile = ../../secrets/vrrr.yaml;
    };
    "kanidm/tailscale-basic-secret" = {
      owner = "kanidm";
      group = "kanidm";
    };
  };

  networking.firewall = {
    trustedInterfaces = [ config.services.tailscale.interfaceName ];
    allowedUDPPorts = [ config.services.tailscale.port ];
  };

  systemd.services.tailscaled.serviceConfig.Environment = [
    "TS_DEBUG_FIREWALL_MODE=nftables"
  ];

  services = {
    tailscale = {
      enable = true;
      # TODO: make this key file handling more generic
      authKeyFile = config.sops.secrets."vrrr/tailscale-key".path;
      port = 30002;
    };
    kanidm.provision = {
      groups = {
        "tailnet_users" = { };
      };

      systems.oauth2 = {
        "tailscale" = {
          displayName = "Tailscale";
          originUrl = "https://login.tailscale.com/a/oauth_response";
          originLanding = "https://login.tailscale.com/";
          basicSecretFile = config.sops.secrets."kanidm/tailscale-basic-secret".path;
          scopeMaps."tailnet_users" = [
            "openid"
            "email"
            "profile"
          ];
        };
      };

    };
  };

  my.services.tailscale-butler.enable = true;
}
