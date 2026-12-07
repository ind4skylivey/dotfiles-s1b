#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "$SCRIPT_DIR/_lib.sh"

CURSOR="${CURSOR:-/home/il1v3y/.local/bin/cursor}"

for target in "$@"; do
  path="$(resolve_path "$target")"
  "$CURSOR" -g "$path" 2>/dev/null || "$CURSOR" "$path"
done

notify_ok "Cursor" "Opened in Cursor"
