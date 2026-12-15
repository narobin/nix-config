{
  config,
  lib,
  pkgs,
  ...
}:
let
  llamaCppOptimized = pkgs.llama-cpp-vulkan.overrideAttrs (old: {
    cmakeFlags = (old.cmakeFlags or [ ]) ++ [
      "-DGGML_VULKAN_CHECK_RESULTS=OFF"
      "-DGGML_LTO=ON"
    ];
  });
  swapCfg = config.services.llama-swap;
  llamaServer = lib.getExe' llamaCppOptimized "llama-server";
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

  systemd.services.llama-swap = {
    serviceConfig = {
      # Persistent disk cache for compiled NVIDIA Vulkan shaders
      CacheDirectory = "llama-swap";
      SupplementaryGroups = [
        "video"
        "render"
      ];
    };
    environment = {
      LD_LIBRARY_PATH = "/run/opengl-driver/lib:/run/opengl-driver-32/lib";
      XDG_DATA_DIRS = "/run/opengl-driver/share";
      # Ensure llama-server finds NVIDIA's Vulkan ICD and skips software renderers
      VK_DRIVER_FILES = "/run/opengl-driver/share/vulkan/icd.d/nvidia_icd.json";

      # Persist compiled Vulkan pipelines across llama-swap restarts
      XDG_CACHE_HOME = "/var/cache/llama-swap";
      __GL_SHADER_DISK_CACHE = "1";
      __GL_SHADER_DISK_CACHE_SKIP_CLEANUP = "1";
      __GL_SHADER_DISK_CACHE_PATH = "/var/cache/llama-swap/nv-shader-cache";
    };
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
              --model ${modelDir}/sweep-next-edit-1.5b.q8_0.v2.gguf \
              --device Vulkan0 \
              --n-gpu-layers 99 \
              --parallel 1 \
              --ctx-size 8192 \
              --batch-size 2048 \
              --ubatch-size 512 \
              --cache-reuse 256 \
              --slot-prompt-similarity 0.1 \
              --threads 4 \
              --no-webui
          '';
        };
        code-light = {
          ttl = -1;
          cmd = ''
            ${llamaServer} \
              --port ''${PORT} \
              --model ${modelDir}/Qwen3.5-4B-Q4_K_M.gguf \
              --jinja \
              -c 16384
          '';
        };
      };
    };
  };
}
