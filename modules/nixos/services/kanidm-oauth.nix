{ config, lib, ... }:
let
  rootConfig = config;
  cfg = config.my.idm;
  clients = cfg.oauthClients;
  confidentialClients = lib.filterAttrs (_: c: !c.public) clients;
in
{
  options.my.idm.oauthClients = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.submodule (
        { config, ... }:
        {
          config.secretFile = lib.mkIf (!config.public) (
            lib.mkDefault rootConfig.sops.secrets.${config.secretName}.path
          );
        }
      )
    );
  };

  config = lib.mkIf (clients != { }) {
    assertions = [
      {
        assertion = cfg.domain != null;
        message = "my.idm.domain (or my.idm.rootDomain) must be set when declaring my.idm.oauthClients";
      }
      {
        assertion = config.services.kanidm.provision.enable;
        message = "services.kanidm.provision.enable must be true when declaring my.idm.oauthClients";
      }
    ];

    sops.secrets = lib.mapAttrs' (
      _: c:
      lib.nameValuePair c.secretName {
        owner = "kanidm";
        group = "kanidm";
      }
    ) confidentialClients;

    services.kanidm.provision = {
      groups = lib.mkMerge (lib.mapAttrsToList (_: c: c.groups) clients);

      systems.oauth2 = lib.mapAttrs (
        _: c:
        {
          inherit (c)
            displayName
            public
            preferShortUsername
            originLanding
            originUrl
            scopeMaps
            claimMaps
            ;
        }
        // lib.optionalAttrs (!c.public) {
          basicSecretFile = c.secretFile;
        }
      ) clients;
    };
  };
}
