{ config, pkgs, ... }:
let
  gpu = config.my.hardware.gpu;
in
{
  imports = [
    ./steam.nix
  ];

  options.my.profiles.server = { };

  config.assertions = [
    {
      assertion = pkgs.stdenv.hostPlatform.isLinux;
      message = "the gaming profile can only be used by Linux machines";
    }
    {
      assertion = gpu.nvidia.enable || gpu.amd.enable;
      message = "the gaming profile requires a gpu to be enabled";
    }
  ];
}
