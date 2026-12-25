---
name: flake-maintenance
description: Inspect or update flake.nix inputs safely, check the stalwart-pr pin, and verify all NixOS and Darwin targets.
---

# Flake Maintenance

Inspect or update `flake.nix` inputs safely and verify all NixOS and `nix-darwin` host targets.

## Steps

1. Inspect `flake.nix` inputs before making changes:
   - Review pinned inputs, including the `stalwart-pr` pin and any `disabledModules` `TODO` notes, to avoid unintentionally dropping overrides or workarounds.

2. Update inputs only when explicitly requested:
   - Prefer targeted updates over full lockfile rewrites:
     ```bash
     nix flake update <input>
     ```

3. Verify all 4 host targets (`vrrr`, `astropath`, `codifier`, `throne-console`) and review lockfile changes:
   - Run the `verify-nix` workflow (`./.agents/skills/verify-nix/scripts/verify.sh` or `direnv exec . ./.agents/skills/verify-nix/scripts/verify.sh`).
   - Inspect `git diff flake.lock` (or summarize updated revisions) to confirm only expected inputs changed.

4. Hand off deployment to the user:
   - Report exact evaluation status for all targets so the user can run `rebuild`/`switch` manually. Never run `nixos-rebuild switch` or `darwin-rebuild switch`.
