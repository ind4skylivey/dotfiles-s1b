#!/usr/bin/env bash
set -euo pipefail

export PATH="$HOME/.emacs.d/bin:$PATH"
export DOOMDIR="${DOOMDIR:-$HOME/.doom.d}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "$SCRIPT_DIR/_lib.sh"

server_up() {
  emacsclient -e '(+ 1 1)' >/dev/null 2>&1
}

if ! server_up; then
  emacs --daemon >/dev/null 2>&1 || true
  # A cold Doom start can take a few seconds: poll instead of sleeping once.
  for _ in $(seq 1 20); do
    server_up && break
    sleep 0.5
  done
fi

if ! server_up; then
  die "Doom Emacs did not start. Run this once:${NL}${NL}~/.emacs.d/bin/doom sync${NL}${NL}Then: emacs --daemon"
fi

exec emacsclient -c -a "" "$@"
