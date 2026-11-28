#!/bin/sh
n="$1"
c="${XDG_RUNTIME_DIR:-/tmp}/waybar-ws-focused"
now="$(date +%s)"
if [ ! -f "$c" ] || [ $((now - $(stat -c %Y "$c"))) -ge 1 ]; then
  niri msg --json workspaces | jq -r 'map(select(.is_focused))[0].idx // 0' > "$c.tmp" && mv "$c.tmp" "$c"
fi
if [ "$(cat "$c")" = "$n" ]; then
  printf '<span background="#5b9bd5" foreground="#0e1722"> %s </span>' "$n"
else
  printf ' %s ' "$n"
fi
