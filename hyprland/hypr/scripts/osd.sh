#!/usr/bin/env bash
# osd.sh volume up|down|mute  |  mic mute  |  brightness up|down
# Changes the value and shows a single replacing notification with a bar.
set -euo pipefail

notify() { # $1 icon, $2 title, $3 percent
    notify-send -a OSD -u low -t 1200 -i "$1" \
        -h string:x-canonical-private-synchronous:osd \
        -h int:value:"$3" "$2" "$3%"
}

case "$1 ${2:-}" in
    "volume up")   wpctl set-mute @DEFAULT_AUDIO_SINK@ 0
                   wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+ ;;
    "volume down") wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- ;;
    "volume mute") wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
    "mic mute")    wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
                   if wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | grep -q MUTED; then
                       notify-send -a OSD -u low -t 1200 -i microphone-sensitivity-muted \
                           -h string:x-canonical-private-synchronous:osd "Microphone" "Muted"
                   else
                       notify-send -a OSD -u low -t 1200 -i microphone-sensitivity-high \
                           -h string:x-canonical-private-synchronous:osd "Microphone" "On"
                   fi
                   exit 0 ;;
    "brightness up")   brightnessctl -e4 -n2 set 5%+ >/dev/null ;;
    "brightness down") brightnessctl -e4 -n2 set 5%- >/dev/null ;;
    *) echo "usage: $0 volume up|down|mute | mic mute | brightness up|down" >&2; exit 2 ;;
esac

case "$1" in
    volume)
        out=$(wpctl get-volume @DEFAULT_AUDIO_SINK@)
        pct=$(awk '{printf "%d", $2 * 100}' <<<"$out")
        if grep -q MUTED <<<"$out"; then
            notify audio-volume-muted "Volume (muted)" "$pct"
        else
            icon=audio-volume-high
            [ "$pct" -lt 66 ] && icon=audio-volume-medium
            [ "$pct" -lt 33 ] && icon=audio-volume-low
            notify "$icon" "Volume" "$pct"
        fi ;;
    brightness)
        pct=$(brightnessctl -m | cut -d, -f4 | tr -d %)
        notify display-brightness "Brightness" "$pct" ;;
esac
