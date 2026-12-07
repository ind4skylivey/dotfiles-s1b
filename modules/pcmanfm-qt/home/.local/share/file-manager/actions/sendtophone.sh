#!/usr/bin/env bash
set -euo pipefail

NL=$'\n'

notify() {
  if command -v notify-send >/dev/null 2>&1; then
    notify-send "$1" "$2"
  else
    zenity --info --no-wrap --text="$2" --title="$1" --timeout=3 2>/dev/null || true
  fi
}

error() {
  zenity --error --no-wrap --text="$1" 2>/dev/null || echo "ERROR: $1" >&2
  exit 1
}

if ! command -v kdeconnect-cli >/dev/null 2>&1; then
  error "kdeconnect-cli not found. Install the kdeconnect package."
fi

if ! command -v zenity >/dev/null 2>&1; then
  error "zenity not found. Install zenity or kdialog for the device picker."
fi

if [ "$#" -eq 0 ]; then
  error "No files selected."
fi

if ! devices_out="$(kdeconnect-cli -a 2>/dev/null)"; then
  error "kdeconnect-cli failed. Is the KDE Connect daemon running?"
fi

mapfile -t device_lines < <(grep -E '^- ' <<<"$devices_out" || true)

if [ "${#device_lines[@]}" -eq 0 ]; then
  error "No connected devices found.${NL}Pair your phone in KDE Connect and ensure it is reachable on the LAN."
fi

declare -a device_ids=()
declare -a device_names=()
zenity_rows=()

for line in "${device_lines[@]}"; do
  # Example: - My Phone: 0123abcd_4567_89ef_0123_456789abcdef on 192.0.2.10 via LAN (paired and reachable)
  if [[ $line =~ ^-\ (.+):\ ([a-f0-9_]+) ]]; then
    device_names+=("${BASH_REMATCH[1]}")
    device_ids+=("${BASH_REMATCH[2]}")
    zenity_rows+=("${BASH_REMATCH[1]}" "${BASH_REMATCH[2]}")
  fi
done

if [ "${#device_ids[@]}" -eq 0 ]; then
  error "Failed to parse KDE Connect device list."
fi

selected_id=""
if [ "${#device_ids[@]}" -eq 1 ]; then
  selected_id="${device_ids[0]}"
else
  selected_id=$(
    zenity --list \
      --title="Send to Phone" \
      --text="Select device:" \
      --column="Device" \
      --column="ID" \
      --hide-column=2 --print-column=2 \
      "${zenity_rows[@]}" 2>/dev/null || true
  )
fi

if [ -z "$selected_id" ]; then
  exit 0
fi

success=true
for file in "$@"; do
  if ! kdeconnect-cli -d "$selected_id" --share "$file" >/dev/null 2>&1; then
    success=false
  fi
done

if [ "$success" = true ]; then
  notify "KDE Connect" "File(s) sent successfully"
else
  error "Failed to send some files to the selected device."
fi
