#!/usr/bin/env bash
# Shared helpers for pcmanfm-qt custom actions.

notify_ok() {
  if command -v notify-send >/dev/null 2>&1; then
    notify-send "$1" "$2"
  fi
}

notify_err() {
  if command -v notify-send >/dev/null 2>&1; then
    notify-send "$1" "$2" -u critical
  fi
}

die() {
  zenity --error --no-wrap --text="$1" 2>/dev/null || echo "ERROR: $1" >&2
  notify_err "File manager" "$1"
  exit 1
}

# First argument: file or directory path from pcmanfm (%f / %F).
resolve_path() {
  local target="${1:-}"
  if [ -z "$target" ] || [ ! -e "$target" ]; then
    die "No valid path selected."
  fi
  printf '%s' "$(readlink -f "$target")"
}

# Directory to open terminal / lazygit / git ops in.
resolve_dir() {
  local target
  target="$(resolve_path "$1")"
  if [ -d "$target" ]; then
    printf '%s' "$target"
  else
    dirname "$target"
  fi
}

elisp_escape() {
  printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'
}
