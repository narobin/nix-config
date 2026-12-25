---
trigger: glob
globs: "**/*.nix"
description: "Nix style, Lix compatibility, my.* module conventions, cross-OS guards, and comment/TODO rules."
---

# Nix Conventions

- **Lix Compatibility**: Target Lix (`pkgs.lixPackageSets.stable.lix`); avoid Nix-only syntax or builtins unsupported by Lix.
- **Module Namespace**: Define custom options under `my.*` (`my.users.*`, `my.profiles.*`, `my.hardware.*`, `my.services.*`) and validate invariants with `config.assertions`.
- **Cross-OS Guards**: In shared modules and profiles, guard platform-specific config with `pkgs.stdenv.hostPlatform.isLinux` / `isDarwin` and option presence checks (`options ? ...`) rather than assuming NixOS or Darwin.
- **Home Manager**: Keep `useGlobalPkgs = true` and `useUserPackages = true` consistent across host configurations.
- **Formatting & Lints**: Use 2-space indentation and `nixfmt`. Keep zero unused bindings (`deadnix`) and zero `statix` errors (fix `statix` warnings where clean).
- **Comments & TODOs**: Write self-documenting Nix; keep comments minimal (non-obvious *why* only) and preserve existing `# TODO:` markers unless directly resolved.
- **Stalwart Pin**: Leave the `stalwart-pr` pin in `flake.nix` (`disabledModules = [ "services/mail/stalwart.nix" ]`, `documentation.doc.enable = false`) intact unless resolving its TODO.
