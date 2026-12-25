{
  config,
  pkgs,
  lib,
  ...
}:
let
  idmCfg = config.my.idm;
in
{
  sops.secrets = {
    "cloudflare/kanidm/certificate" = {
      owner = "kanidm";
      group = "kanidm";
    };
    "cloudflare/kanidm/private-key" = {
      owner = "kanidm";
      group = "kanidm";
    };
    "kanidm/admin-password" = {
      owner = "kanidm";
      group = "kanidm";
    };
    "kanidm/idm-admin-password" = {
      owner = "kanidm";
      group = "kanidm";
    };
  };

  my.services.cloudflareTunnels.kanidm = {
    ingress.${idmCfg.domain} = "https://127.0.0.1:8443";
    originRequest = {
      caPool = ../core-nixos/origin_ca_ecc_root.pem;
      originServerName = idmCfg.domain;
    };
  };

  services.kanidm = {
    package = pkgs.kanidmWithSecretProvisioning_1_12;

    server = {
      enable = true;
      settings = {
        bindaddress = "127.0.0.1:8443";
        domain = idmCfg.rootDomain;
        origin = "https://${idmCfg.domain}";
        tls_chain = config.sops.secrets."cloudflare/kanidm/certificate".path;
        tls_key = config.sops.secrets."cloudflare/kanidm/private-key".path;
      };
    };

    provision = {
      enable = true;

      adminPasswordFile = config.sops.secrets."kanidm/admin-password".path;
      idmAdminPasswordFile = config.sops.secrets."kanidm/idm-admin-password".path;

      groups = {
        "idm_people_on_boarding" = { };
      };

      persons = lib.mapAttrs (_: inst: {
        displayName = inst.name;
        inherit (inst.idm) mailAddresses groups;
      }) config.my.users.users;
    };
  };
}
