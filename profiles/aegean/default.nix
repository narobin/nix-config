{
  pkgs,
  lib,
  config,
  ...
}:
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
      assertion = config.my.idm.domain != null;
      message = "the aegean profile requires my.idm.domain to be specified";
    }
  ];
}
