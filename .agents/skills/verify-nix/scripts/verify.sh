#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../../.." && pwd -P)"

# Reuse shared devenv PATH + statix errfmt helper without duplicating logic.
# shellcheck source=../../../hooks/common.sh
source "$REPO_ROOT/.agents/hooks/common.sh"

cd "$REPO_ROOT"

if ! command -v nixfmt >/dev/null 2>&1 || ! command -v statix >/dev/null 2>&1 || ! command -v deadnix >/dev/null 2>&1; then
  if [ -z "${VERIFY_NIX_REEXEC:-}" ]; then
    export VERIFY_NIX_REEXEC=1
    exec direnv exec "$REPO_ROOT" "$0" "$@"
  fi
  echo "Required Nix lint/format tools not found on PATH." >&2
  exit 1
fi

CHECK_ALL=0
if [ "${1:-}" = "--all" ]; then
  CHECK_ALL=1
  shift
fi

mapfile -t TARGET_NIX < <(
  {
    if [ "$CHECK_ALL" -eq 1 ]; then
      git ls-files '*.nix'
      git ls-files --others --exclude-standard '*.nix'
    elif [ "$#" -gt 0 ]; then
      printf '%s\n' "$@"
    else
      git status --porcelain --untracked-files=all \
        | sed -E 's/^...//; s/.* -> //' \
        | grep -E '\.nix$' || true
    fi
  } | sort -u | while IFS= read -r f; do
    [ -f "$f" ] && printf '%s\n' "$f"
  done
)

if [ "${#TARGET_NIX[@]}" -gt 0 ]; then
  nixfmt --check "${TARGET_NIX[@]}"
  for f in "${TARGET_NIX[@]}"; do
    statix check "$f" || true
  done
  run_statix_errfmt "${TARGET_NIX[@]}"
  deadnix --fail "${TARGET_NIX[@]}"
fi

nix flake check --all-systems --keep-going
nix eval --no-write-lock-file --json .#darwinConfigurations --apply 'builtins.mapAttrs (_: cfg: cfg.system.drvPath)' >/dev/null
