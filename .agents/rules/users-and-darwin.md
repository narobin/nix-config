---
trigger: glob
globs: "**/users/**, **/hosts/codifier.nix, **/hosts/throne-console.nix, **/profiles/workstation-darwin/**, **/profiles/core-darwin/**"
description: "Multi-user modules, Homebrew zap cleanup, and Zed declarative config constraints."
---

# Users & macOS (Darwin)

- **Multi-User Wiring**: Define and enable user accounts through `modules/shared/users.nix` (`my.users.users.<name>`) so system users, Home Manager, and platform guards stay synchronized.
- **Homebrew Cleanup**: `profiles/workstation-darwin/brew.nix` sets `onActivation.cleanup = "zap"` -- any cask, formula, or mas app not declared in Nix will be uninstalled on activation.
- **Zed Configuration**: `users/noah/zed.nix` sets `mutableUserSettings = false`, making global Zed settings read-only; use repo-local `.zed/` overrides for project-specific settings rather than expecting UI edits to persist globally.
