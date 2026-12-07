#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "$SCRIPT_DIR/_lib.sh"

dir="$(resolve_dir "$1")"
root="$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null)" || die "Not a git repository:\n$dir"

kitty --directory="$root" lazygit &
notify_ok "lazygit" "$root"
