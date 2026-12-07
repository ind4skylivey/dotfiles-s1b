#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "$SCRIPT_DIR/_lib.sh"

require_cmd kitty "kitty not found."

dir="$(resolve_dir "$1")"
launch_detached "kitty" kitty --directory="$dir"
notify_ok "Kitty" "$dir"
