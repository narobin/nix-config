#!/usr/bin/env bash
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
# shellcheck source=./common.sh
source "$SCRIPT_DIR/common.sh"

INPUT="$(cat)" || { printf '{}\n'; exit 0; }
command -v jq >/dev/null 2>&1 || { printf '{}\n'; exit 0; }

CALL_CWD="$(jq -r '.cwd // ""' <<<"$INPUT" 2>/dev/null || true)"
[ -n "$CALL_CWD" ] || CALL_CWD="$REPO_ROOT"

TARGET_PATH="$(jq -r '.toolCall.args.Path // .toolCall.args.path // .toolCall.args.TargetFile // .toolCall.args.AbsolutePath // .toolCall.args.file_path // ""' <<<"$INPUT" 2>/dev/null || true)"
[ -n "$TARGET_PATH" ] || { printf '{}\n'; exit 0; }

CANON_TARGET="$(canon_path "$TARGET_PATH" "$CALL_CWD" 2>/dev/null || true)"
if [ -n "$CANON_TARGET" ] && is_inside_repo "$CANON_TARGET" && [ -f "$CANON_TARGET" ]; then
  REL_PATH="${CANON_TARGET#"$REPO_ROOT"/}"
  if [[ "$REL_PATH" =~ (\.nix$|^flake\.(nix|lock)$|^devenv\.(nix|yaml|lock)$) ]]; then
    ARTIFACT_DIR="$(jq -r '.artifactDirectoryPath // ""' <<<"$INPUT" 2>/dev/null || true)"
    CONV_ID="$(jq -r '.conversationId // "default"' <<<"$INPUT" 2>/dev/null || true)"
    STATE_DIR="$(hook_state_dir "$ARTIFACT_DIR")"
    TOUCHED_FILE="$STATE_DIR/.touched_${CONV_ID}"
    if ! grep -Fxq "$REL_PATH" "$TOUCHED_FILE" 2>/dev/null; then
      printf '%s\n' "$REL_PATH" >>"$TOUCHED_FILE" 2>/dev/null || true
    fi
  fi

  if [[ "$CANON_TARGET" == *.nix ]] && command -v nixfmt >/dev/null 2>&1; then
    nixfmt "$CANON_TARGET" >/dev/null 2>&1 || true
  fi
fi

printf '{}\n'
exit 0
