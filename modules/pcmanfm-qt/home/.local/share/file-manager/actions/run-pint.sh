#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "$SCRIPT_DIR/_lib.sh"

LERD_PHP="${LERD_PHP:-$HOME/.local/share/lerd/bin/php}"
if ! command -v "$LERD_PHP" >/dev/null 2>&1; then
  command -v php >/dev/null 2>&1 || die "PHP not found at $LERD_PHP (and no php in PATH)."
  LERD_PHP="$(command -v php)"
fi

output=""
failed=false

for target in "$@"; do
  path="$(resolve_path "$target")"
  dir="$(resolve_dir "$path")"

  if ! root="$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null)"; then
    failed=true
    output+="$path${NL}Not a git repository.${NL}${NL}"
    continue
  fi

  pint=""
  if [ -x "$root/vendor/bin/pint" ]; then
    pint="$root/vendor/bin/pint"
  elif command -v pint >/dev/null 2>&1; then
    pint="$(command -v pint)"
  else
    failed=true
    output+="$path${NL}Laravel Pint not found in $root/vendor/bin/pint${NL}${NL}"
    continue
  fi

  rel="$(realpath --relative-to="$root" "$path")"
  if ! line="$(cd "$root" && "$LERD_PHP" "$pint" "$rel" 2>&1)"; then
    failed=true
    output+="$rel${NL}$line${NL}${NL}"
  else
    output+="$rel: OK${NL}"
  fi
done

if [ "$failed" = true ]; then
  die "$output"
fi

notify_ok "Pint" "Formatted $# item(s)"
zenity --info --no-wrap --text="$output" --title="Pint" 2>/dev/null || true
