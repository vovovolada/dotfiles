# dots

niri + Waybar + eww rice, with a custom GTK launcher.

## Install

    git clone <this repo> ~/dotfiles
    cd ~/dotfiles
    sh install.sh

Existing files are backed up as `*.bak-<timestamp>`.

## You need

niri, waybar, swaybg, eww, python3 with PyGObject, gtk-layer-shell (with
introspection bindings), and the fonts/icons used in the configs.
On Alpine, use `apk search` to find the exact package names; eww may need
to be built from source.

## Edit after installing

- Monitor names in `~/.config/niri/config.kdl` (`niri msg outputs`)
- Hostname and GPU rows in `~/.config/eww/eww.yuck`
- Nvidia-specific env vars, if you are not on Nvidia
- Alpine uses OpenRC, not systemd, so use `spawn-at-startup` in niri
  instead of `systemctl --user`
