# sourced by wifi-menu / bt-menu
note() { notify-send -a "${APP:-menu}" "$@" 2>/dev/null || true; }

# pick <prompt> [lines]  - shows the global LINE array, prints chosen index
pick() {
  local prompt=$1 n=${2:-14} out i
  if fuzzel --help 2>&1 | grep -q -- '--index'; then
    printf '%s\n' "${LINE[@]}" | fuzzel --dmenu --index --width 48 --lines "$n" --prompt "$prompt"
  else
    out=$(printf '%s\n' "${LINE[@]}" | fuzzel --dmenu --width 48 --lines "$n" --prompt "$prompt") || return 1
    for i in "${!LINE[@]}"; do
      [ "${LINE[$i]}" = "$out" ] && { echo "$i"; return 0; }
    done
    return 1
  fi
}
