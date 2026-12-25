#!/bin/sh
set -eu

PLUGIN_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(CDPATH= cd -- "$PLUGIN_DIR/../../.." && pwd)

if [ -x "$REPO_ROOT/.devenv/profile/bin/mcp-nixos" ]; then
  exec "$REPO_ROOT/.devenv/profile/bin/mcp-nixos" "$@"
fi

DIRENV_BIN=$(command -v direnv || true)
if [ -z "$DIRENV_BIN" ]; then
  for candidate in \
    "/etc/profiles/per-user/${USER:-}/bin/direnv" \
    "${HOME:-}/.nix-profile/bin/direnv" \
    "/run/current-system/sw/bin/direnv" \
    "/opt/homebrew/bin/direnv" \
    "/usr/local/bin/direnv"
  do
    if [ -x "$candidate" ]; then
      DIRENV_BIN="$candidate"
      break
    fi
  done
fi

if [ -n "$DIRENV_BIN" ]; then
  exec "$DIRENV_BIN" exec "$REPO_ROOT" mcp-nixos "$@"
fi

echo "mcp-nixos not found: run 'direnv allow' or 'devenv shell' first." >&2
exit 1
