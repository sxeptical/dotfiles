#!/usr/bin/env bash
# screenshot.sh region|screen|edit
# Saves to ~/Pictures/Screenshots and copies to clipboard.
set -euo pipefail

dir="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
mkdir -p "$dir"
file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"

case "${1:-region}" in
    region)
        geom=$(slurp -d) || exit 0   # Esc cancels quietly
        grim -g "$geom" "$file" ;;
    screen)
        grim "$file" ;;
    edit)
        geom=$(slurp -d) || exit 0
        grim -g "$geom" - | swappy -f - -o "$file"
        [ -f "$file" ] || exit 0 ;;
    *)
        echo "usage: $0 region|screen|edit" >&2; exit 2 ;;
esac

wl-copy < "$file"
notify-send -a Screenshot -i "$file" "Screenshot saved" "$(basename "$file") (copied)"
