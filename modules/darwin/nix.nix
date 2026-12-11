{ ... }:
{
  nix.gc = {
    automatic = true;
    interval = [
      {
        Hour = 3;
        Minute = 15;
      }
    ];
    options = "--delete-older-than 7d";
  };
}
