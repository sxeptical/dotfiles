#!/usr/bin/env bash
# Pick an entry from cliphist with rofi and copy it back.
pkill -x rofi && exit 0
sel=$(cliphist list | rofi -dmenu -i -p "clipboard" -display-columns 2) || exit 0
printf '%s' "$sel" | cliphist decode | wl-copy
