#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "$SCRIPT_DIR/_lib.sh"

require_cmd kitty "kitty not found."
require_cmd lazygit "lazygit not found."

dir="$(resolve_dir "$1")"
root="$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null)" || die "Not a git repository:${NL}$dir"

launch_detached "lazygit" kitty --directory="$root" lazygit
notify_ok "lazygit" "$root"
