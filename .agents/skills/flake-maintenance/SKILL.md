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

3. Review lockfile changes and hand off deployment to the user:
   - Inspect `git diff flake.lock` (or summarize updated revisions) to confirm only expected inputs changed.
   - The `Stop` hook automatically evaluates all 4 host targets (`vrrr`, `astropath`, `codifier`, `throne-console`) when you finish; hand off `rebuild`/`switch` to the user. Never run `nixos-rebuild switch` or `darwin-rebuild switch`.
