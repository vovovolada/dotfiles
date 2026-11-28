#!/bin/sh
# Installs these dots into $HOME. Existing files are backed up as *.bak-<time>.
set -eu
cd "$(dirname "$0")"
STAMP=$(date +%Y%m%d-%H%M%S)

echo "==> Checking for required programs"
for c in niri waybar swaybg eww python3 git; do
  command -v "$c" >/dev/null 2>&1 || echo "   missing: $c"
done
python3 - <<'PY' 2>/dev/null || echo "   missing: python gobject / gtk-layer-shell (needed by the launcher)"
import gi
gi.require_version("Gtk", "3.0")
gi.require_version("GtkLayerShell", "0.1")
PY

echo "==> Installing files"
find home -type f > /tmp/dots-files.$$
while read -r f; do
  rel="${f#home/}"
  dest="$HOME/$rel"
  mkdir -p "$(dirname "$dest")"
  if [ -e "$dest" ]; then
    mv "$dest" "$dest.bak-$STAMP"
  fi
  cp "$f" "$dest"
  if grep -Iq '@HOME@' "$dest"; then
    sed -i "s|@HOME@|$HOME|g" "$dest"
  fi
  echo "   $rel"
done < /tmp/dots-files.$$
rm -f /tmp/dots-files.$$
[ -f "$HOME/.local/bin/launcher" ] && chmod +x "$HOME/.local/bin/launcher"

cat <<'MSG'

==> Done. Things to check by hand:
   1. Monitor names in ~/.config/niri/config.kdl (run: niri msg outputs)
   2. ~/.config/eww/eww.yuck: hostname/distro label and GPU row are hardcoded
   3. Remove any Nvidia-specific env lines if you are on AMD/Intel
   4. ~/.local/bin must be in your PATH
   5. Log out and start niri again
MSG
