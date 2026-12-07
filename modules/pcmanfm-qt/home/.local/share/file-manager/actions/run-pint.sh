#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "$SCRIPT_DIR/_lib.sh"

LERD_PHP="${LERD_PHP:-/home/il1v3y/.local/share/lerd/bin/php}"
output=""
failed=false

for target in "$@"; do
  path="$(resolve_path "$target")"
  dir="$(resolve_dir "$path")"
  root="$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null)" || die "Not a git repository:\n$dir"

  pint=""
  if [ -x "$root/vendor/bin/pint" ]; then
    pint="$root/vendor/bin/pint"
  elif command -v pint >/dev/null 2>&1; then
    pint="$(command -v pint)"
  else
    die "Laravel Pint not found in:\n$root/vendor/bin/pint"
  fi

  rel="$(realpath --relative-to="$root" "$path")"
  if ! line="$(cd "$root" && "$LERD_PHP" "$pint" "$rel" 2>&1)"; then
    failed=true
    output+="$rel\n$line\n\n"
  else
    output+="$rel: OK\n"
  fi
done

if [ "$failed" = true ]; then
  zenity --error --no-wrap --text="$output" 2>/dev/null || die "$output"
  exit 1
fi

notify_ok "Pint" "Formatted $# item(s)"
zenity --info --no-wrap --text="$output" --title="Pint" 2>/dev/null || true
