#!/usr/bin/env bash
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
# shellcheck source=./common.sh
source "$SCRIPT_DIR/common.sh"

INPUT="$(cat)" || { printf '{}\n'; exit 0; }
command -v jq >/dev/null 2>&1 || { printf '{}\n'; exit 0; }

TERM_REASON="$(jq -r '.terminationReason // ""' <<<"$INPUT" 2>/dev/null || true)"
FULLY_IDLE="$(jq -r '.fullyIdle // false' <<<"$INPUT" 2>/dev/null || true)"
CONT_ACTIVE="$(jq -r '.continuationActive // false' <<<"$INPUT" 2>/dev/null || true)"
ARTIFACT_DIR="$(jq -r '.artifactDirectoryPath // ""' <<<"$INPUT" 2>/dev/null || true)"
CONV_ID="$(jq -r '.conversationId // "default"' <<<"$INPUT" 2>/dev/null || true)"

# Only gate normal completions so cancellations, errors, token limits, and continuations never loop.
if [ "$TERM_REASON" != "NO_TOOL_CALL" ] || [ "$FULLY_IDLE" != "true" ] || [ "$CONT_ACTIVE" = "true" ]; then
  printf '{}\n'
  exit 0
fi

STATE_DIR="$(hook_state_dir "$ARTIFACT_DIR")"
BASELINE_FILE="$STATE_DIR/.baseline_${CONV_ID}"
TOUCHED_FILE="$STATE_DIR/.touched_${CONV_ID}"
STATE_FILE="$STATE_DIR/.stop_verify_${CONV_ID}"

declare -A TARGET_SET=()
if [ -f "$TOUCHED_FILE" ]; then
  while IFS= read -r rel; do
    [ -n "$rel" ] && [ -f "$REPO_ROOT/$rel" ] && TARGET_SET["$rel"]=1
  done <"$TOUCHED_FILE"
fi

if [ -f "$BASELINE_FILE" ]; then
  while IFS=$'\t' read -r cur_hash rel; do
    [ -n "$rel" ] || continue
    base_hash="$(awk -F'\t' -v p="$rel" '$2 == p {print $1; exit}' "$BASELINE_FILE" 2>/dev/null || true)"
    if [ "$cur_hash" != "$base_hash" ]; then
      TARGET_SET["$rel"]=1
    fi
  done < <(snapshot_dirty_nix)
elif [ ! -f "$TOUCHED_FILE" ] && [ -z "$ARTIFACT_DIR" ]; then
  # Allow standalone CLI invocation without a session baseline to inspect all dirty Nix files.
  while IFS=$'\t' read -r _ rel; do
    [ -n "$rel" ] && TARGET_SET["$rel"]=1
  done < <(snapshot_dirty_nix)
fi

if [ "${#TARGET_SET[@]}" -eq 0 ]; then
  printf '{}\n'
  exit 0
fi

mapfile -t DIRTY_FILES < <(printf '%s\n' "${!TARGET_SET[@]}" | sort)

NIX_FILES=()
for rel in "${DIRTY_FILES[@]}"; do
  if [[ "$rel" == *.nix ]] && [ -f "$REPO_ROOT/$rel" ]; then
    NIX_FILES+=("$REPO_ROOT/$rel")
  fi
done

run_lint_tool() {
  local tool="$1"
  shift
  if command -v "$tool" >/dev/null 2>&1; then
    "$tool" "$@"
  elif command -v direnv >/dev/null 2>&1; then
    direnv exec "$REPO_ROOT" "$tool" "$@"
  else
    return 0
  fi
}

run_statix_check() {
  if command -v statix >/dev/null 2>&1; then
    run_statix_errfmt "$@"
  elif command -v direnv >/dev/null 2>&1; then
    local status=0 file out
    for file in "$@"; do
      [ -f "$file" ] || continue
      out="$(direnv exec "$REPO_ROOT" statix check -o errfmt "$file" 2>/dev/null || true)"
      if printf '%s\n' "$out" | grep -Eq '>[0-9]+:[0-9]+:E(rror)?:'; then
        printf '%s\n' "$out" >&2
        status=1
      fi
    done
    return "$status"
  else
    return 0
  fi
}

if [ "${#NIX_FILES[@]}" -gt 0 ]; then
  FMT_ERR="$(run_lint_tool nixfmt --check "${NIX_FILES[@]}" 2>&1)" || emit_continue "nixfmt check failed:
$FMT_ERR"
  STATIX_ERR="$(run_statix_check "${NIX_FILES[@]}" 2>&1)" || emit_continue "statix error-level check failed:
$STATIX_ERR"
  DEADNIX_ERR="$(run_lint_tool deadnix --fail "${NIX_FILES[@]}" 2>&1)" || emit_continue "deadnix check failed:
$DEADNIX_ERR"
fi

TREE_HASH="$(
  {
    git -C "$REPO_ROOT" diff HEAD -- "${DIRTY_FILES[@]}" 2>/dev/null || true
    for rel in "${DIRTY_FILES[@]}"; do
      [ -f "$REPO_ROOT/$rel" ] && printf '%s\n' "$rel" && sha256sum "$REPO_ROOT/$rel"
    done
  } | sha256sum | awk '{print $1}'
)"

if [ -f "$STATE_FILE" ] && [ "$(cat "$STATE_FILE" 2>/dev/null || true)" = "$TREE_HASH" ]; then
  printf '{}\n'
  exit 0
fi

if command -v nix >/dev/null 2>&1; then
  FLAKE_ERR="$(
    cd "$REPO_ROOT" && {
      nix flake check --all-systems --keep-going 2>&1 \
        && nix eval --no-write-lock-file --json .#darwinConfigurations --apply 'builtins.mapAttrs (_: cfg: cfg.system.drvPath)' >/dev/null 2>&1
    }
  )" || emit_continue "Flake/Darwin evaluation failed:
$(printf '%s' "$FLAKE_ERR" | tail -c 2000)"
fi

printf '%s\n' "$TREE_HASH" >"$STATE_FILE" 2>/dev/null || true
printf '{}\n'
exit 0
