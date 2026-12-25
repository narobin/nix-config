{ config, pkgs, ... }:
let
  profileCfg = config.my.profiles.kybernet;
  srvCfg = config.services.step-ca;
  caDomain = "ca.internal";
  sopsTemplate = {
    sopsFile = ./secrets.yaml;
  };
  rootCA = ../../certs/root_ca.crt;
  acmeEnv = pkgs.writeText "acme-step-ca.env" ''
    LEGO_CA_CERTIFICATES=${rootCA}
  '';
in
{
  sops.secrets = {
    "step-ca/intermediate_key" = sopsTemplate;
    "step-ca/intermediate_password" = sopsTemplate;
  };

  systemd.services = {
    step-ca.serviceConfig.LoadCredential = [
      "intermediate_key:${config.sops.secrets."step-ca/intermediate_key".path}"
    ];
    "acme-ca.internal" = {
      after = [ "step-ca.service" ];
      wants = [ "step-ca.service" ];
    };
    "acme-mail.internal" = {
      after = [ "step-ca.service" ];
      wants = [ "step-ca.service" ];
    };
  };

  security.acme = {
    acceptTerms = true;
    defaults = {
      email = "admin@kyber.land";
      server = "https://[::1]:3100/acme/acme/directory";
      environmentFile = acmeEnv;
    };
  };

  services = {
    step-ca = {
      enable = true;
      address = "[::1]";
      port = 3100;
      intermediatePasswordFile = config.sops.secrets."step-ca/intermediate_password".path;
      settings = {
        root = rootCA;
        federatedRoots = null;
        crt = ../../certs/intermediate_ca.crt;
        key = "/run/credentials/step-ca.service/intermediate_key";
        insecureAddress = "";
        dnsNames = [
          "::1"
          caDomain
        ]
        ++ profileCfg.tailscaleIPs;
        logger = {
          format = "text";
        };
        db = {
          type = "badgerv2";
          dataSource = "/var/lib/step-ca/db";
          badgerFileLoadingMode = "";
        };
        authority = {
          policy = {
            x509 = {
              allow.dns = [ "*.internal" ];
              allowWildcardNames = false;
            };
          };
          provisioners = [
            {
              type = "JWK";
              name = "noah@kyber.land";
              key = {
                use = "sig";
                kty = "EC";
                kid = "Qt89NgEp_mDIgZgtL05PDPhQ6EXJwtymWeBsX7ibLzs";
                crv = "P-256";
                alg = "ES256";
                x = "_oq4dYKST4fm0KqdvfH6otWSC3NplkoN5KQzjJdXGCI";
                y = "o0pH4F6Xr-N1ZvpWT6gFSG9IDjpNcYoHdKyDmnR9dBI";
              };
              encryptedKey = "eyJhbGciOiJQQkVTMi1IUzI1NitBMTI4S1ciLCJjdHkiOiJqd2sranNvbiIsImVuYyI6IkEyNTZHQ00iLCJwMmMiOjYwMDAwMCwicDJzIjoiQi1PaDVKQ2ZOd1V0STFJcnFmSG5vdyJ9.D6dHvz1E1m6svvFzLxyJEXZPyj8sz3YjE3aF2zMlyTQY-mEtU3PYbg.lpCwIEMJdhSAGofb.-sgl8q5fG0TzgEw9KyY9X5JpQuceta-grFJ0miR-rwyAxpF5ZOtSLn4Bs40Q7Do_cwYNrFfBYTkKc_gJMapGqct1iKe81pPgY9lWGtYoJOtzXqcsLWKPH1-4pSVgQvBH3ZGG9KeIQpXDEPNjRuS2o4ONuNI42habjT7D4RbdWq7RwOf-KOBv65xERg2Lxznw60_jX1rw45I1NM_ngjF03Gum0gedTp7Cs1BPbtsjlSBmMzj3P5PRlDCj-qyiFtMQxbQ2mBfhoV8ANcH-vG135ZeMYTYVBFSy4qIGQksQYx3ofgkYU9qjgDPuO01XZP8nT4dOkz5iod7uY9ZULoY.lXDz0icsBipXVGlgOwO1-g";
            }
            {
              type = "ACME";
              name = "acme";
            }
          ];
        };
        tls = {
          cipherSuites = [
            "TLS_ECDHE_ECDSA_WITH_CHACHA20_POLY1305_SHA256"
            "TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256"
          ];
          minVersion = 1.2;
          maxVersion = 1.3;
          renegotiation = false;
        };
      };
    };

    blocky.settings.customDNS.mapping.${caDomain} =
      builtins.concatStringsSep "," profileCfg.tailscaleIPs;

    nginx.virtualHosts."ca.internal" = {
      enableACME = true;
      forceSSL = true;
      locations."/" = {
        proxyPass = "https://[::1]:${toString srvCfg.port}";
        extraConfig = ''
          proxy_ssl_server_name on;
          proxy_ssl_name ca.internal;
          proxy_ssl_trusted_certificate ${rootCA};
          proxy_ssl_verify on;
        '';
      };
    };
  };
}
