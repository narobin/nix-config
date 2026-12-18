{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.profiles.kybernet;
in
{
  imports = [
    ./cloudflare.nix
    ./foundationdb.nix
    ./garage.nix
    ./matrix.nix
    # ./stalwart.nix
  ];

  options.my.profiles.kybernet = {
    baseDomain = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "example.com";
      description = "base public domain used for hosted services";
    };

    cloudflareTunnelId = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "00000000-0000-0000-0000-000000000000";
      description = "ID of tunnel used to expose public services";
    };
  };

  config.assertions = [
    {
      assertion = cfg.baseDomain != null;
      message = "baseDomain must be set when kybernet profile is enabled";
    }
    {
      assertion = config.services.kanidm.server.enable && config.services.kanidm.provision.enable;
      message = "kanidm and kanidm provision must be enabled for matrix (continuwuity) to be enabled";
    }
    {
      assertion = cfg.cloudflareTunnelId != null;
      message = "cloudflare tunnel ID must be set when the kybernet profile is enabled";
    }
    {
      assertion = pkgs.stdenv.hostPlatform.isLinux;
      message = "the kybernet profile can only be used by Linux machines";
    }
  ];
}
