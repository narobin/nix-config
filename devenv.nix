{
  pkgs,
  lib,
  ...
}:
let
  statixScript = pkgs.writeShellScript "statix-staged-errors-only" ''
    status=0
    for file in "$@"; do
      # Print readable warnings and errors to the commit output
      ${lib.getExe pkgs.statix} check "$file" || true

      # Fail the commit only when errfmt reports an Error-level finding
      if ${lib.getExe pkgs.statix} check -o errfmt "$file" 2>/dev/null | ${lib.getExe pkgs.gnugrep} -Eq '>[0-9]+:[0-9]+:E(rror)?:'; then
        status=1
      fi
    done
    exit "$status"
  '';
in
{
  packages = with pkgs; [
    nixd
    nixfmt
    statix
    deadnix
    nvd
    nix-tree
    nh
    jq
    mcp-nixos
    sops
    age
    git
    kanidm_1_12
    cloudflared
  ];

  git-hooks = {
    package = pkgs.prek;
    hooks = {
      nixfmt = {
        enable = true;
        raw.stage_fixed = true;
      };
      statix = {
        enable = true;
        verbose = true;
        pass_filenames = lib.mkForce true;
        entry = lib.mkForce "${statixScript}";
      };
      deadnix.enable = true;
      gitleaks.enable = true;
    };
  };

  scripts = {
    fmt.exec = "nixfmt .";
    lint.exec = ''
      statix check .
      deadnix --fail .
    '';
    lint-fix.exec = ''
      statix fix .
      deadnix --edit .
      nixfmt .
    '';
    check.exec = ''
      set -euo pipefail
      nix flake check --all-systems --keep-going
      nix eval --no-write-lock-file --json .#darwinConfigurations --apply 'builtins.mapAttrs (_: cfg: cfg.system.drvPath)' >/dev/null
    '';
    # Swap `os` for `darwin` (macOS) or `home` (standalone Home Manager)
    switch.exec = "nh os switch .";
    test-build.exec = "nh os test .";
    update.exec = "nix flake update";
  };
}
