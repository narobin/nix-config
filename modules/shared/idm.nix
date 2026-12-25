{ config, lib, ... }:
let
  cfg = config.my.idm;
in
{
  options.my.idm = {
    rootDomain = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "example.com";
      description = "Root domain served by Kanidm";
    };

    domain = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = if cfg.rootDomain != null then "idm.${cfg.rootDomain}" else null;
      example = "idm.example.com";
      description = "Public FQDN of the Kanidm instance";
    };

    oauthClients = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule (
          { name, ... }:
          {
            options = {
              displayName = lib.mkOption {
                type = lib.types.str;
                default = name;
                description = "Display name shown in Kanidm";
              };

              public = lib.mkOption {
                type = lib.types.bool;
                default = false;
                description = "Whether this is a public OAuth2 client (no basic secret)";
              };

              preferShortUsername = lib.mkOption {
                type = lib.types.bool;
                default = false;
                description = "Return short username instead of SPN in preferred_username";
              };

              originLanding = lib.mkOption {
                type = lib.types.str;
                description = "Landing URL in Kanidm app listing";
              };

              originUrl = lib.mkOption {
                type = lib.types.coercedTo lib.types.str lib.singleton (lib.types.listOf lib.types.str);
                description = "OAuth2 redirect callback URL(s)";
              };

              secretName = lib.mkOption {
                type = lib.types.str;
                default = "kanidm/${name}-basic-secret";
                description = "sops secret key name for confidential clients";
              };

              secretFile = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = null;
                description = "Resolved filesystem path to the basic secret file";
              };

              issuerUrl = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = if cfg.domain != null then "https://${cfg.domain}/oauth2/openid/${name}" else null;
                readOnly = true;
                description = "OIDC discovery/issuer URL for this client";
              };

              groups = lib.mkOption {
                type = lib.types.attrsOf (
                  lib.types.submodule {
                    options = {
                      members = lib.mkOption {
                        type = lib.types.listOf lib.types.str;
                        default = [ ];
                      };
                    };
                  }
                );
                default = { };
                description = "Kanidm groups provisioned for this OAuth client";
              };

              scopeMaps = lib.mkOption {
                type = lib.types.attrsOf (lib.types.listOf lib.types.str);
                default = { };
                description = "Mapping of Kanidm groups to OAuth2 scopes";
              };

              claimMaps = lib.mkOption {
                type = lib.types.attrsOf (
                  lib.types.submodule {
                    options = {
                      joinType = lib.mkOption {
                        type = lib.types.enum [
                          "array"
                          "csv"
                          "ssv"
                        ];
                        default = "csv";
                      };
                      valuesByGroup = lib.mkOption {
                        type = lib.types.attrsOf (lib.types.listOf lib.types.str);
                        default = { };
                      };
                    };
                  }
                );
                default = { };
                description = "Mapping of claim names to Kanidm group values";
              };
            };
          }
        )
      );
      default = { };
      description = "Declarative OAuth2/OIDC clients managed by Kanidm";
    };
  };
}
