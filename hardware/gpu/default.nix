{ lib, ... }: {
  imports = [
    ./nvidia.nix
  ];

  options.my.hardware.gpu = {
    nvidia = {
      enable = lib.mkEnableOption "nvidia support";
      legacy = lib.mkEnableOption "nvidia legacy drivers";
    };
    amd.enable = lib.mkEnableOption "amd gpu support";
  };

  config.assertions = [ ];
}
