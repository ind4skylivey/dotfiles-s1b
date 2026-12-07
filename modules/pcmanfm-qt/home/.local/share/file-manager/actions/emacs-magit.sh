#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "$SCRIPT_DIR/_lib.sh"
dir="$(resolve_dir "$1")"
escaped="$(elisp_escape "$dir")"
exec "$SCRIPT_DIR/doom-emacsclient.sh" --eval "(magit \"$escaped\")"
