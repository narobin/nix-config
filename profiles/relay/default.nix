{ lib, pkgs, ... }:
{
  imports = [
    ./proxy.nix
    ./tailscale.nix
  ];

  options.my.profiles.relay = {
    externalInterface = lib.mkOption {
      type = lib.types.str;
      default = "ens3";
      description = "External network interface exposed for inbound relay traffic";
    };
  };

  config.assertions = [
    {
      assertion = pkgs.stdenv.hostPlatform.isLinux;
      message = "the relay role can only be used by Linux machines";
    }
  ];
}
