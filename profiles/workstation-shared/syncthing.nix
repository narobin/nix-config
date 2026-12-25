{
  config,
  lib,
  options,
  ...
}:
let
  host = config.my.hostName;
  syncthingSecret = {
    sopsFile = ./secrets.yaml;
    # TODO: make this flexible for multiple users
    owner = "noah";
  };
in
{
  config = {
    sops.secrets = {
      "syncthing/${host}/cert" = syncthingSecret;
      "syncthing/${host}/key" = syncthingSecret;
    };
  }
  // lib.optionalAttrs (options ? networking.firewall) {
    networking.firewall = {
      allowedTCPPorts = [ 22000 ];
      allowedUDPPorts = [
        22000
        21027
      ];
    };
  };
}
