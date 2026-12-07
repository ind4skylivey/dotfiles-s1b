#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "$SCRIPT_DIR/_lib.sh"

CURSOR="${CURSOR:-$HOME/.local/bin/cursor}"
require_cmd "$CURSOR" "Cursor not found at $CURSOR"

failed=""
for target in "$@"; do
  path="$(resolve_path "$target")"
  # -g (goto) is for files; folders open as plain workspaces.
  if [ -d "$path" ]; then
    "$CURSOR" "$path" || failed+="$path${NL}"
  else
    "$CURSOR" -g "$path" || failed+="$path${NL}"
  fi
done

[ -z "$failed" ] || die "Cursor failed to open:${NL}$failed"
notify_ok "Cursor" "Opened in Cursor"
