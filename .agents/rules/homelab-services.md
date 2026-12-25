---
trigger: glob
globs: "**/profiles/kybernet/**, **/profiles/aegean/**, **/profiles/relay/**, **/profiles/orange/**, **/modules/nixos/services/**"
description: "Homelab service exposure (tailscale-butler), Kanidm OIDC provisioning, Step-CA/ACME, and relay conventions."
---

# Homelab Services

- **Service Exposure**: Expose internal services via `my.services.tailscale-butler.services.<name>` instead of opening public firewall ports (`networking.firewall.allowedTCPPorts`).
- **Kanidm OIDC**: Pair OIDC client provisioning across `kanidm.provision.groups`, `kanidm.provision.systems.oauth2`, and corresponding user `idm.groups` memberships.
- **PKI & DNS Ordering**: Respect dependency and boot/resolution ordering across `step-ca`, `acme` certificate issuance/renewal, and `blocky` local DNS.
- **Relay Forwarding**: `astropath` acts as the edge `haproxy` relay forwarding traffic to backend services on `vrrr`; keep frontend/backend mappings aligned across both hosts.
