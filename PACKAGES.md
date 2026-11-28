# Install these first (Alpine: use `apk search <name>`)

Desktop: niri, waybar, swaybg, swaylock, swayidle, fuzzel, wob, brightnessctl
Apps: kitty, firefox, yazi, fastfetch
Widgets: eww (may need building from source; put it on your PATH)
Audio: pipewire, pipewire-pulse, wireplumber (provides wpctl)
System: bash, dbus (provides dbus-send), NetworkManager (wifi menu), bluez (bluetooth menu)
Python bits: python3, PyGObject, gtk3, gtk-layer-shell (with introspection) for the launcher and calendar popup
Theming: Papirus icons, Bibata cursor, Noto Sans, gsettings schemas / dconf

# Edit after installing
- Replace `gentoo-pipewire-launcher` in niri's config: start pipewire,
  pipewire-pulse and wireplumber yourself (Alpine has no such script).
- Monitor names in config.kdl (`niri msg outputs`).
- Hostname and GPU rows in ~/.config/eww/eww.yuck.
- Make sure ~/.local/bin is in your PATH.
- Alpine uses OpenRC and elogind, not systemd.
