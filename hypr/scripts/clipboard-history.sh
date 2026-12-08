#!/usr/bin/env bash
set -euo pipefail

CLIPHIST="$HOME/.local/bin/cliphist"
if [ ! -x "$CLIPHIST" ]; then
  CLIPHIST=cliphist
fi

# Remember where we came from so the paste lands in the app that opened the picker.
window=$(hyprctl activewindow -j 2>/dev/null | sed -n 's/.*"address": "\([^"]*\)".*/\1/p' | head -1)

# Pick a history entry. rofi exits non-zero / empty on Escape.
id=$("$CLIPHIST" list | rofi -dmenu -p 'clipboard: ' | cut -f1) || exit 0
[ -n "$id" ] || exit 0

# Put the selected entry on the clipboard (the watcher re-stores it at the top).
"$CLIPHIST" decode "$id" | wl-copy

# Wait for rofi to close and focus to return, then fake Ctrl+V into the original window.
sleep 0.15

send_v() {
  local state="$1"
  local dispatch="hl.dsp.send_key_state({ mods = \"CTRL\", key = \"V\", state = \"$state\""
  if [ -n "$window" ]; then
    dispatch+=", window = \"address:$window\""
  fi
  dispatch+=" })"
  hyprctl dispatch "$dispatch" >/dev/null
}

send_v down
send_v up
