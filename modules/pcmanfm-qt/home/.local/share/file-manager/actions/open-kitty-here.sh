#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "$SCRIPT_DIR/_lib.sh"

dir="$(resolve_dir "$1")"
kitty --directory="$dir" &
notify_ok "Kitty" "$dir"
