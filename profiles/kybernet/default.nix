{ config, lib, ... }:
let
  cfg = config.my.profile.kybernet;
in
{
  imports = [
    ./matrix.nix
    ./cloudflare.nix
  ];

  options.my.profile.kybernet = {
    enable = lib.mkEnableOption "standard kybernet server profile";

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

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.baseDomain != null;
        message = "baseDomain must be set when kybernet profile is enabled";
      }
    ];
  };
}
