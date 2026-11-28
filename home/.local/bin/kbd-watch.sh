#!/bin/sh
FIFO="$XDG_RUNTIME_DIR/wob.sock"
D=$(ls -d /sys/class/leds/*kbd_backlight* 2>/dev/null | head -n1)
[ -z "$D" ] && exit 1
MAX=$(cat "$D/max_brightness")
last=$(cat "$D/brightness")
while sleep 0.15; do
    cur=$(cat "$D/brightness")
    if [ "$cur" != "$last" ]; then
        last=$cur
        [ -p "$FIFO" ] && echo $((cur * 100 / MAX)) > "$FIFO"
    fi
done
