---
trigger: glob
globs: "**/profiles/smart-home/**"
description: "Home Assistant YAML !include split and Matter/Thread sysctl & firewall invariants."
---

# Smart Home & Matter/Thread

- **Home Assistant YAML Split**: Preserve the `!include` separation between UI-managed YAML files and declarative `./hass/*.yaml` configs; do not overwrite UI-managed state with immutable Nix stores.
- **Matter/Thread Networking**: In `matter.nix`, preserve `networking.firewall.checkReversePath = "loose"`, `nf_conntrack` sysctls, IPv6 router advertisement (`RA`) settings, and `fd00::/8` UDP firewall rules required for Thread border routing.
