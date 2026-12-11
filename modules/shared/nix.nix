{ pkgs, ... }:
{
  nixpkgs.config = {
    hardeningSpace = [
      "pie"
      "format"
      "fortify"
      "stackprotector"
      "relro"
      "bindnow"
    ];

    allowUnfree = true;
  };

  nix = {
    package = pkgs.lixPackageSets.stable.lix;
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      auto-optimise-store = true;
    };
  };

  programs.nix-ld.enable = true;
}
