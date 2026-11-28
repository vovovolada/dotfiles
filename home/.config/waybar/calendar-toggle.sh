#!/bin/sh
if pgrep -f 'kitty --class calendar' >/dev/null; then
  pkill -f 'kitty --class calendar'
else
  exec kitty --class calendar \
    -o remember_window_size=no \
    -o initial_window_width=32c \
    -o initial_window_height=13c \
    -o confirm_os_window_close=0 \
    -e python3 "$HOME/.config/waybar/cal-popup.py"
fi
