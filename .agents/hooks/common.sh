#!/usr/bin/env bash

HOOKS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_ROOT="$(cd "$HOOKS_DIR/../.." && pwd -P)"

# Non-interactive hook and skill processes skip interactive direnv shell hooks.
if [ -d "$REPO_ROOT/.devenv/profile/bin" ]; then
  PATH="$REPO_ROOT/.devenv/profile/bin:$PATH"
  export PATH
fi

emit_deny() {
  local reason="$1"
  if command -v jq >/dev/null 2>&1; then
    jq -cn --arg reason "$reason" '{decision: "deny", reason: $reason}'
  else
    local esc="${reason//\\/\\\\}"
    esc="${esc//\"/\\\"}"
    printf '{"decision":"deny","reason":"%s"}\n' "$esc"
  fi
  exit 0
}

emit_ask() {
  local reason="$1"
  jq -cn --arg reason "$reason" '{decision: "ask", reason: $reason}'
  exit 0
}

emit_continue() {
  local reason="$1"
  jq -cn --arg reason "$reason" '{decision: "continue", reason: $reason}'
  exit 0
}

canon_path() {
  local raw="$1"
  local base="$2"

  case "$raw" in
    "~") raw="$HOME" ;;
    "~/"*) raw="$HOME/${raw#\~/}" ;;
    "\$HOME") raw="$HOME" ;;
    "\$HOME/"*) raw="$HOME/${raw#\$HOME/}" ;;
    "\${HOME}") raw="$HOME" ;;
    "\${HOME}/"*) raw="$HOME/${raw#\$\{HOME\}/}" ;;
  esac

  if [[ "$raw" != /* ]]; then
    raw="$base/$raw"
  fi

  if realpath -m -- "$raw" 2>/dev/null; then
    return 0
  fi

  # BSD realpath on macOS may lack -m for nonexistent paths; resolve nearest existing ancestor.
  local cur="$raw"
  local suffix=""
  while [ ! -e "$cur" ] && [ "$cur" != "/" ]; do
    local seg="${cur##*/}"
    suffix="${seg}${suffix:+/$suffix}"
    cur="${cur%/*}"
    [ -n "$cur" ] || cur="/"
  done

  local resolved_base
  resolved_base="$(cd "$cur" 2>/dev/null && pwd -P)" || return 1

  local IFS='/'
  local -a parts=()
  local part
  for part in $suffix; do
    case "$part" in
      ""|".") ;;
      "..")
        if [ "${#parts[@]}" -gt 0 ]; then
          unset 'parts[${#parts[@]}-1]'
        elif [ "$resolved_base" != "/" ]; then
          resolved_base="${resolved_base%/*}"
          [ -n "$resolved_base" ] || resolved_base="/"
        fi
        ;;
      *)
        parts+=("$part")
        ;;
    esac
  done

  if [ "${#parts[@]}" -eq 0 ]; then
    printf '%s\n' "$resolved_base"
  elif [ "$resolved_base" = "/" ]; then
    printf '/%s\n' "${parts[*]}"
  else
    printf '%s/%s\n' "$resolved_base" "${parts[*]}"
  fi
}

is_inside_repo() {
  local target="$1"
  [[ "$target" == "$REPO_ROOT" || "$target" == "$REPO_ROOT/"* ]]
}

is_secret_relpath() {
  local rel="$1"
  [[ "$rel" == ".sops.yaml" \
    || "$rel" == "secrets" \
    || "$rel" == secrets/* \
    || "$rel" =~ (^|/)secrets\.ya?ml$ \
    || "$rel" =~ (^|/)secrets\.(json|env|ini)$ \
    || "$rel" =~ \.sops\.(yaml|yml|json|env|ini)$ \
    || "$rel" =~ (^|/)(age-)?keys\.txt$ \
    || "$rel" =~ \.age$ ]]
}

run_statix_errfmt() {
  local status=0
  local file out
  for file in "$@"; do
    [ -f "$file" ] || continue
    out="$(statix check -o errfmt "$file" 2>/dev/null || true)"
    if printf '%s\n' "$out" | grep -Eq '>[0-9]+:[0-9]+:E(rror)?:'; then
      printf '%s\n' "$out" >&2
      status=1
    fi
  done
  return "$status"
}

hook_state_dir() {
  local artifact_dir="$1"
  local dir
  if [ -n "$artifact_dir" ]; then
    dir="$artifact_dir/scratch"
  else
    dir="/tmp/agy-stop-verify"
  fi
  mkdir -p "$dir" 2>/dev/null || dir="/tmp"
  printf '%s\n' "$dir"
}

snapshot_dirty_nix() {
  local rel
  while IFS= read -r rel; do
    [ -n "$rel" ] || continue
    if [ -f "$REPO_ROOT/$rel" ]; then
      sha256sum "$REPO_ROOT/$rel" | awk -v p="$rel" '{print $1 "\t" p}'
    fi
  done < <(
    git -C "$REPO_ROOT" status --porcelain --untracked-files=all 2>/dev/null \
      | sed -E 's/^...//; s/.* -> //' \
      | grep -E '(\.nix$|^flake\.(nix|lock)$|^devenv\.(nix|yaml|lock)$)' \
      | sort -u \
      || true
  )
}

