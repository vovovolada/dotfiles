#!/bin/sh
for p in fuzzel wofi rofi anyrun tofi-drun; do
  if pgrep -x "$p" >/dev/null; then pkill -x "$p"; exit 0; fi
done
if   command -v fuzzel    >/dev/null; then exec fuzzel
elif command -v wofi      >/dev/null; then exec wofi --show drun
elif command -v rofi      >/dev/null; then exec rofi -show drun
elif command -v anyrun    >/dev/null; then exec anyrun
elif command -v tofi-drun >/dev/null; then exec tofi-drun
fi
