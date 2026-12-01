{ ... }:
{
  imports = [
    ./home-assistant.nix
    ./meter.nix
    ./mqtt.nix
    ./matter.nix
  ];
}
