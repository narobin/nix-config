{
  config,
  lib,
  pkgs,
  ...
}:
let
  swapCfg = config.services.llama-swap;
  llamaServer = lib.getExe' pkgs.llama-cpp "llama-server";
  modelDir = "/var/lib/llama-swap/models";
in
{
  systemd.tmpfiles.rules = [
    "d /var/lib/llama-swap/models 0755 root root -"
    "Z /var/lib/llama-swap/models ~0755 root root -"
  ];

  my.services.tailscale-butler.services.orange = {
    https = swapCfg.port;
  };

  services.llama-swap = {
    enable = true;
    port = 11343;
    settings = {
      globalTTL = 600;
      peerRefresh = 300;

      models = {
        next-edit = {
          ttl = -1;
          cmd = ''
            ${llamaServer} \
              --port ''${PORT} \
              --model ${modelDir}/sweep-next-edit-1.5b.q8_0.v2.gguf
          '';
        };
        code-light = {
          ttl = -1;
          cmd = ''
            ${llamaServer} \
              --port ''${PORT} \
              --model ${modelDir}/Phi-4-mini-instruct-Q4_K_M.gguf \
              --jinja \
              -c 12288
          '';
        };
      };
    };
  };
}
