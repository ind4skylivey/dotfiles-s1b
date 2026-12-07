#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "$SCRIPT_DIR/_lib.sh"

require_cmd wl-copy "wl-copy not found (install wl-clipboard)."

path="$(resolve_path "$1")"
dir="$(resolve_dir "$path")"
root="$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null)" || die "Not a git repository:${NL}$dir"

relpath="$(realpath --relative-to="$root" "$path")"
printf '%s' "$relpath" | wl-copy || die "wl-copy failed (is a Wayland session running?)."
notify_ok "Git path" "Copied: $relpath"
