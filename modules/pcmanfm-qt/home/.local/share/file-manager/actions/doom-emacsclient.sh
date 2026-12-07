#!/usr/bin/env bash
set -euo pipefail

export PATH="$HOME/.emacs.d/bin:$PATH"
export DOOMDIR="${DOOMDIR:-$HOME/.doom.d}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "$SCRIPT_DIR/_lib.sh"

if ! emacsclient -e '(+ 1 1)' 2>/dev/null; then
  emacs --daemon 2>/dev/null || true
  sleep 1
fi

if ! emacsclient -e '(+ 1 1)' 2>/dev/null; then
  die "Doom Emacs no arrancó. Ejecutá una vez:\n\n~/.emacs.d/bin/doom sync\n\nLuego: emacs --daemon"
fi

exec emacsclient -c -a "" "$@"
