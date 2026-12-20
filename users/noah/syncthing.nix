{ osConfig, lib, ... }:
lib.optionalAttrs (osConfig.my.profiles ? workstation) {
  services.syncthing =
    let
      host = osConfig.my.profiles.workstation.hostname;
    in
    {
      enable = true;
      cert = osConfig.sops.secrets."syncthing/${host}/cert".path;
      key = osConfig.sops.secrets."syncthing/${host}/key".path;
      overrideFolders = true;
      overrideDevices = true;
      settings = {
        devices = {
          "codifier".id = "DLZHM6Z-EMWTNOC-JRLWXLI-BWCIXMI-4DUWX5R-LGTOAIB-UXSXNSS-U6DXCQA";
          "vrrr".id = "FTB6SPN-TBSPVV5-ZALDWMR-QP52SJE-SJJNW5D-4TI7LBT-4POVVH2-OV237QA";
          "noahs-iphone".id = "MBEJNTC-T54UBTA-E5HA4TD-RVNVVZJ-WU4T5YN-NOLX52Z-U4BLBL3-457AHAH";
        };
        folders = {
          "shared" = {
            path = "~/Shared";
            devices = [
              "codifier"
              "vrrr"
              "noahs-iphone"
            ];
          };
        };
      };
    };
}
