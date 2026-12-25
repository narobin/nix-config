---
name: add-service-or-profile
description: Add a new NixOS, Darwin, or homelab service profile following my.*, Kanidm OIDC, and tailscale-butler conventions.
---

# Add Service or Profile

Create a new NixOS, `nix-darwin`, or homelab service profile conforming to repository conventions.

## Steps

1. Look up exact module options before writing Nix code:
   - Query `nix-mcp_nixos-mcp` (`nix` tool) for NixOS, Home Manager, and `nix-darwin` option names and types.
   - Query Context7 for third-party Nix module documentation when needed.

2. Place the module in the appropriate location and follow `my.*` conventions:
   - Put reusable service wrappers under `modules/nixos/services/` and host/role compositions under `profiles/<group>/`.
   - Expose configuration under `my.*` options with clear types, defaults, and `config.assertions` for invalid combinations.

3. Wire internal exposure and authentication:
   - Expose internal homelab web services through `my.services.tailscale-butler.services.<name>`.
   - Configure OIDC authentication via `kanidm.provision` and grant user access via `idm.groups`.

4. Handle secrets safely:
   - Declare required `sops.secrets` or `sops.templates` placeholders in Nix.
   - Stop and ask the user to provision the encrypted keys manually—do not attempt to read, decrypt, or edit encrypted `sops` secrets.

5. Validate the changes:
   - Follow the `verify-nix` skill (`./.agents/skills/verify-nix/scripts/verify.sh` or `direnv exec . ./.agents/skills/verify-nix/scripts/verify.sh`).
