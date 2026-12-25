{
  pkgs,
  lib,
  config,
  ...
}:
let
  cfg = config.my.profiles.aegean;
in
{
  imports = [
    ../core-shared

    ./forge.nix
    ./immich.nix
    ./jellyfin.nix
    ./kanidm.nix
    ./miniflux.nix
    ./tailscale.nix
    ./vaultwarden.nix
  ];

  options.my.profiles.aegean = {
    baseDomain = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = config.my.network.tailnetDomain;
      example = "aegean-penny.ts.net";
    };
    idmRoot = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "example.com";
    };
    idmDomain = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = if cfg.idmRoot != null then "idm.${cfg.idmRoot}" else null;
      example = "idm.example.com";
    };
  };

  config.assertions = [
    {
      assertion = pkgs.stdenv.hostPlatform.isLinux;
      message = "the aegean profile can only be used by Linux machines";
    }
    {
      assertion = config.my.profiles.aegean.baseDomain != null;
      message = "the aegean profile requires baseDomain to be specified";
    }
    {
      assertion = config.my.profiles.aegean.idmDomain != null;
      message = "the aegean profile requires idmDomain to be specified";
    }
  ];
}
