#!/usr/bin/env bash
# Searchable cheatsheet built live from `hyprctl binds`, so it never drifts
# from the config. Only binds with a description are shown.
pkill -x rofi && exit 0
hyprctl binds -j | jq -r '
    def mods: [ (if .modmask/64 % 2 >= 1 then "SUPER" else empty end),
                (if .modmask/4  % 2 >= 1 then "CTRL"  else empty end),
                (if .modmask/8  % 2 >= 1 then "ALT"   else empty end),
                (if .modmask    % 2 >= 1 then "SHIFT" else empty end) ];
    .[] | select(.has_description and .submap == "")
        | "\((mods + [.key]) | join(" + "))\t\(.description)"' |
    awk -F'\t' '{ printf "%-28s %s\n", $1, $2 }' |
    rofi -dmenu -i -p "keybinds" -no-custom >/dev/null
