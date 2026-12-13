{ config, ... }:
let
  cfg = config.my.profiles.workstation.remote-desktop;
in
{
  my.services.remote-desktop = {
    inherit (cfg) enable;
    inherit (cfg) user;
  };
}
