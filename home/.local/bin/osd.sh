#!/bin/sh
FIFO="$XDG_RUNTIME_DIR/wob.sock"
SINK=@DEFAULT_AUDIO_SINK@
KBD="$(brightnessctl -l -m | grep -i kbd | cut -d, -f1 | head -n1)"

send() { [ -p "$FIFO" ] && echo "$1" > "$FIFO"; }

vol() {
    v=$(wpctl get-volume $SINK)
    case "$v" in
        *MUTED*) send 0 ;;
        *) send "$(echo "$v" | awk '{printf "%d", $2*100}')" ;;
    esac
}

case "$1" in
    vol-up)   wpctl set-volume -l 1.0 $SINK 5%+; vol ;;
    vol-down) wpctl set-volume $SINK 5%-; vol ;;
    vol-mute) wpctl set-mute $SINK toggle; vol ;;
    bri-up)   send "$(brightnessctl --class=backlight -m set 5%+ | cut -d, -f4 | tr -d %)" ;;
    bri-down) send "$(brightnessctl --class=backlight -m set 5%- | cut -d, -f4 | tr -d %)" ;;
    kbd-up)   send "$(brightnessctl -d "$KBD" -m set +1 | cut -d, -f4 | tr -d %)" ;;
    kbd-down) send "$(brightnessctl -d "$KBD" -m set 1- | cut -d, -f4 | tr -d %)" ;;
esac
