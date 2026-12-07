#!/usr/bin/env bash
# Shared helpers for file-manager custom actions (pcmanfm-qt, luciole).

# Real newline for multi-line messages: "line one${NL}line two".
# shellcheck disable=SC2034 # used by scripts that source this file
NL=$'\n'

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

# require_cmd <command-or-path> <message shown when it is missing>
require_cmd() {
  command -v "$1" >/dev/null 2>&1 || die "$2"
}

# launch_detached <label> <command...>
# Starts a GUI program in the background without tying it to the file manager's
# stdio, and only reports success if it did not die right away.
launch_detached() {
  local label="$1" pid
  shift
  nohup "$@" >/dev/null 2>&1 &
  pid=$!
  sleep 0.5
  if ! kill -0 "$pid" 2>/dev/null && ! wait "$pid" 2>/dev/null; then
    die "$label failed to start."
  fi
}

# First argument: file or directory path from the file manager (%f / %F).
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
