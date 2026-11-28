#!/usr/bin/env bash
# niri-screenshare-fix.sh
# Makes Discord/Vesktop screen sharing work on niri + OpenRC (no systemd).
# Safe to re-run. Put it in ~/.local/bin and call it from niri config.kdl:
#   spawn-at-startup "sh" "-c" "sleep 2 && ~/.local/bin/niri-screenshare-fix.sh"

set -u

log()  { printf '\033[1;32m[screenshare]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[screenshare]\033[0m %s\n' "$*" >&2; }

PORTAL_DIR="$HOME/.config/xdg-desktop-portal"
PORTAL_CONF="$PORTAL_DIR/niri-portals.conf"
BIN_DIR="$HOME/.local/bin"

# ---------------------------------------------------------------- 1. checks
if [ -z "${WAYLAND_DISPLAY:-}" ]; then
    warn "WAYLAND_DISPLAY is not set. Run this from inside your niri session."
    exit 1
fi

if [ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]; then
    warn "No D-Bus session bus. Start niri with: dbus-run-session niri-session"
    warn "(or 'dbus-run-session niri'), or make sure elogind + dbus are running."
    exit 1
fi

missing=0
for f in /usr/libexec/xdg-desktop-portal /usr/libexec/xdg-desktop-portal-gnome; do
    if [ ! -x "$f" ]; then
        warn "Missing: $f"
        missing=1
    fi
done
if [ "$missing" = 1 ]; then
    warn "Install with:"
    warn "  sudo emerge -av sys-apps/xdg-desktop-portal sys-apps/xdg-desktop-portal-gnome sys-apps/xdg-desktop-portal-gtk"
    exit 1
fi

# ------------------------------------------------- 2. environment for portals
export XDG_CURRENT_DESKTOP=niri
export XDG_SESSION_TYPE=wayland
export XDG_SESSION_DESKTOP=niri

# OpenRC: no --systemd flag, only update the D-Bus activation environment
dbus-update-activation-environment \
    WAYLAND_DISPLAY DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE XDG_SESSION_DESKTOP
log "D-Bus activation environment updated"

# ---------------------------------------------------------- 3. portals.conf
mkdir -p "$PORTAL_DIR"
if [ -f "$PORTAL_CONF" ] && ! grep -q 'default=gnome' "$PORTAL_CONF"; then
    cp "$PORTAL_CONF" "$PORTAL_CONF.bak.$(date +%s)"
    log "Backed up old $PORTAL_CONF"
fi
cat > "$PORTAL_CONF" <<'EOF'
[preferred]
default=gnome;gtk;
org.freedesktop.impl.portal.Access=gtk;
org.freedesktop.impl.portal.Notification=gtk;
org.freedesktop.impl.portal.Secret=gnome-keyring;
EOF
log "Wrote $PORTAL_CONF"

# ------------------------------------------------------ 4. PipeWire running?
if ! pgrep -x pipewire >/dev/null || ! pgrep -x wireplumber >/dev/null; then
    log "PipeWire/WirePlumber not running, starting them"
    if command -v gentoo-pipewire-launcher >/dev/null; then
        setsid -f gentoo-pipewire-launcher >/dev/null 2>&1
    else
        setsid -f pipewire >/dev/null 2>&1
        setsid -f wireplumber >/dev/null 2>&1
        setsid -f pipewire-pulse >/dev/null 2>&1
    fi
    sleep 2
else
    log "PipeWire + WirePlumber already running"
fi

# ----------------------------------------------- 5. restart the portal stack
log "Restarting portals"
pkill -x xdg-desktop-portal       2>/dev/null
pkill -f xdg-desktop-portal-gnome 2>/dev/null
pkill -f xdg-desktop-portal-gtk   2>/dev/null
pkill -f xdg-desktop-portal-wlr   2>/dev/null   # wlr portal does NOT work with niri
sleep 1

# Poke the portal so D-Bus activates it with the fresh environment
dbus-send --session --print-reply \
    --dest=org.freedesktop.portal.Desktop \
    /org/freedesktop/portal/desktop \
    org.freedesktop.DBus.Peer.Ping >/dev/null 2>&1
sleep 1

# ------------------------------------------------------------ 6. Discord wrapper
mkdir -p "$BIN_DIR"
DISCORD_BIN=""
for c in discord Discord vesktop vesktop-bin discord-canary; do
    if command -v "$c" >/dev/null 2>&1; then DISCORD_BIN="$c"; break; fi
done

if [ -n "$DISCORD_BIN" ]; then
    cat > "$BIN_DIR/discord-wayland" <<EOF
#!/bin/sh
# Native Wayland + PipeWire screen capture
export XDG_CURRENT_DESKTOP=niri
exec $DISCORD_BIN \\
    --enable-features=WebRTCPipeWireCapturer,UseOzonePlatform \\
    --ozone-platform=wayland \\
    "\$@"
EOF
    chmod +x "$BIN_DIR/discord-wayland"
    log "Created $BIN_DIR/discord-wayland (wraps '$DISCORD_BIN')"
else
    warn "No discord/vesktop binary found in PATH. If it's Flatpak, see the notes below."
fi

# ------------------------------------------------------------ 7. verify
echo
log "Status:"
check() {
    if pgrep -f "$2" >/dev/null; then echo "  [ok]   $1"; else echo "  [FAIL] $1"; fi
}
check "pipewire"                   "^pipewire$|/pipewire$"
check "wireplumber"                "wireplumber"
check "xdg-desktop-portal"         "libexec/xdg-desktop-portal$|^xdg-desktop-portal$"
check "xdg-desktop-portal-gnome"   "xdg-desktop-portal-gnome"

if dbus-send --session --print-reply --dest=org.freedesktop.DBus \
     /org/freedesktop/DBus org.freedesktop.DBus.ListNames 2>/dev/null \
     | grep -q 'org.gnome.Mutter.ScreenCast'; then
    echo "  [ok]   niri ScreenCast D-Bus interface present"
else
    echo "  [FAIL] org.gnome.Mutter.ScreenCast not on the bus (niri built without screencast / no dbus?)"
fi

cat <<'EOF'

Next:
  1. Fully quit Discord (check 'pkill -f discord'), then start it with: discord-wayland
  2. Voice channel -> Share Your Screen. On Wayland you should get a GNOME-style
     picker from the portal instead of the blank Discord one.

Flatpak Discord/Vesktop instead? Run once:
  flatpak override --user --socket=wayland --talk-name=org.freedesktop.portal.Desktop <app-id>
  flatpak override --user --env=XDG_CURRENT_DESKTOP=niri <app-id>
and launch with the same flags via 'flatpak run <app-id> --enable-features=WebRTCPipeWireCapturer --ozone-platform=wayland'
EOF
