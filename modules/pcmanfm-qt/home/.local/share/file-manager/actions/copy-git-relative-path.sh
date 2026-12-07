#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "$SCRIPT_DIR/_lib.sh"

path="$(resolve_path "$1")"
dir="$(resolve_dir "$path")"
root="$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null)" || die "Not a git repository:\n$dir"

relpath="$(realpath --relative-to="$root" "$path")"
printf '%s' "$relpath" | wl-copy
notify_ok "Git path" "Copied: $relpath"
