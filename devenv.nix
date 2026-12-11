{
  pkgs,
  ...
}:
{
  packages = with pkgs; [
    nixd
    nixfmt
    statix
    deadnix
    nvd
    nix-tree
    nh
    sops
    age
    git
    kanidm_1_12
  ];

  git-hooks.hooks = {
    nixfmt.enable = true;
    statix.enable = true;
    deadnix.enable = true;
    gitleaks.enable = true;
  };

  scripts = {
    fmt.exec = "nixfmt .";
    lint.exec = ''
      statix check .
      deadnix --fail .
    '';
    check.exec = "nix flake check --all-systems --keep-going";
    # Swap `os` for `darwin` (macOS) or `home` (standalone Home Manager)
    switch.exec = "nh os switch .";
    test-build.exec = "nh os test .";
    update.exec = "nix flake update";
  };
}
