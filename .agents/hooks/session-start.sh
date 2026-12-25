#!/usr/bin/env bash
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
# shellcheck source=./common.sh
source "$SCRIPT_DIR/common.sh"

INPUT="$(cat)" || { printf '{}\n'; exit 0; }
command -v jq >/dev/null 2>&1 || { printf '{}\n'; exit 0; }

ARTIFACT_DIR="$(jq -r '.artifactDirectoryPath // ""' <<<"$INPUT" 2>/dev/null || true)"
CONV_ID="$(jq -r '.conversationId // "default"' <<<"$INPUT" 2>/dev/null || true)"
STATE_DIR="$(hook_state_dir "$ARTIFACT_DIR")"

snapshot_dirty_nix >"$STATE_DIR/.baseline_${CONV_ID}" 2>/dev/null || true
printf '{}\n'
exit 0
