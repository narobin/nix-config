{ lib, ... }: {
  imports = [
    # ../hardware/server

    ../profiles/core-nixos
    ../profiles/server
    ../profiles/relay
  ];

  hardware.facter.reportPath = ./astropath.facter.json;

  networking.hostName = "astropath";
  nixpkgs.hostPlatform = "x86_64-linux";
  system.stateVersion = "26.05";

  my = {
    users.users.noah.enable = true;
  };

  boot.loader = {
    systemd-boot.enable = lib.mkForce false;
    grub = {
      enable = true;
    };
  };

  disko.devices = {
    disk = {
      main = {
        device = "/dev/sda";
        type = "disk";
        content = {
          type = "gpt";
          partitions = {
            boot = {
              size = "1M";
              type = "EF02";
            };
            swap = {
              size = "4G";
              content = {
                type = "swap";
                randomEncryption = true;
              };
            };
            root = {
              size = "100%";
              content = {
                type = "btrfs";
                extraArgs = [ "-f" ];
                subvolumes = {
                  "@root" = {
                    mountpoint = "/";
                    mountOptions = [
                      "compress=zstd"
                      "noatime"
                    ];
                  };
                  "@nix" = {
                    mountpoint = "/nix";
                    mountOptions = [
                      "compress=zstd"
                      "noatime"
                      "nodev"
                    ];
                  };
                  "@home" = {
                    mountpoint = "/home";
                    mountOptions = [
                      "compress=zstd"
                      "noatime"
                      "noexec"
                      "nosuid"
                      "nodev"
                    ];
                  };
                  "@log" = {
                    mountpoint = "/var/log";
                    mountOptions = [
                      "compress=zstd"
                      "noatime"
                      "noexec"
                      "nosuid"
                      "nodev"
                    ];
                  };
                };
              };
            };
          };
        };
      };
    };
  };

  # swapDevices = [
  #   {
  #     device = "/dev/disk/by-partlabel/disk-main-swap";
  #   }
  # ];
}
