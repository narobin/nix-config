_: {
  programs = {
    direnv = {
      enable = true;
      nix-direnv.enable = true;
      enableZshIntegration = true;
      enableFishIntegration = true;
    };

    devenv = {
      enable = true;
      enableFishIntegration = true;
    };
  };
}
