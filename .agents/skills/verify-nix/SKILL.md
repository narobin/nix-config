---
name: verify-nix
description: Run Nix formatting, statix/deadnix lints, and flake plus nix-darwin evaluations after editing Nix files.
---

# Verify Nix Changes

Run repository formatting, linting, and NixOS/nix-darwin evaluation checks after modifying Nix files.

## Steps

1. Run the verification script from the repository root:
   ```bash
   ./.agents/skills/verify-nix/scripts/verify.sh
   ```
   If Nix tools are not on `$PATH`, run through `direnv`:
   ```bash
   direnv exec . ./.agents/skills/verify-nix/scripts/verify.sh
   ```

2. Confirm each check performed by `verify.sh` passes:
   - `nixfmt --check` — checks formatting on changed `.nix` files (pass `--all` or explicit paths to check others).
   - `statix check -o errfmt` (blocking) and `statix check` (advisory) — checks for Nix anti-patterns on target files.
   - `deadnix --fail` — detects unused Nix bindings on target files.
   - `nix flake check --all-systems --keep-going` — evaluates all flake outputs and NixOS configurations.
   - `nix eval --no-write-lock-file` on `darwinConfigurations` — verifies all `nix-darwin` targets (matching `direnv exec . check`).

3. Optional dry-build check (never run `nixos-rebuild switch` or `darwin-rebuild switch`):
   ```bash
   nix build --dry-run .#nixosConfigurations.<host>.config.system.build.toplevel
   nix build --dry-run .#darwinConfigurations.<host>.system
   ```

## Validation

Report exact pass/fail status from `verify.sh` (and any dry-build command run) before finishing.
