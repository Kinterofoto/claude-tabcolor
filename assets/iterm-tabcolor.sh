#!/usr/bin/env bash
# iterm-tabcolor.sh — Set the iTerm2 tab color from inside Claude Code (or any shell).
# Usage: iterm-tabcolor.sh <color|#rrggbb|off>
# Works by writing iTerm2's proprietary escape codes to the real controlling tty,
# since Claude Code captures normal stdout and it never reaches the terminal.

set -euo pipefail

color="${1:-}"

if [ -z "$color" ]; then
  echo "uso: iterm-tabcolor.sh <color|#rrggbb|off>"
  echo "colores: red green blue orange yellow purple pink cyan white gray off"
  exit 1
fi

# Resolve the real tty. Inside Claude Code the Bash subprocess has no controlling
# terminal, so we walk UP the process tree until we hit an ancestor that does
# (the iTerm session, e.g. ttys004).
find_tty() {
  local pid="$1" tty="" i=0
  while [ "$pid" -gt 1 ] && [ "$i" -lt 12 ]; do
    tty="$(ps -o tty= -p "$pid" 2>/dev/null | tr -d ' ')"
    case "$tty" in
      ttys*|tty*) echo "$tty"; return 0 ;;
    esac
    pid="$(ps -o ppid= -p "$pid" 2>/dev/null | tr -d ' ')"
    [ -z "$pid" ] && break
    i=$((i+1))
  done
  return 1
}

TTY="$(find_tty "$PPID" || true)"
if [ -z "$TTY" ]; then
  echo "no pude detectar el tty (¿estás en iTerm?)" >&2; exit 1
fi
DEV="/dev/$TTY"

# Map name -> "R G B". Edit/add your own here.
case "$(echo "$color" | tr '[:upper:]' '[:lower:]')" in
  red)    r=255; g=40;  b=40  ;;
  green)  r=46;  g=204; b=113 ;;
  blue)   r=52;  g=152; b=219 ;;
  orange) r=230; g=126; b=34  ;;
  yellow) r=241; g=196; b=15  ;;
  purple) r=155; g=89;  b=182 ;;
  pink)   r=255; g=105; b=180 ;;
  cyan)   r=26;  g=188; b=156 ;;
  white)  r=236; g=240; b=241 ;;
  gray|grey) r=127; g=140; b=141 ;;
  off|clear|default|reset)
    printf '\033]6;1;bg;*;default\a' > "$DEV"
    echo "tab color reseteado ($DEV)"
    exit 0
    ;;
  \#*)
    hex="${color#\#}"
    r=$((16#${hex:0:2})); g=$((16#${hex:2:2})); b=$((16#${hex:4:2}))
    ;;
  *)
    echo "color desconocido: $color" >&2; exit 1 ;;
esac

printf '\033]6;1;bg;red;brightness;%d\a' "$r"   > "$DEV"
printf '\033]6;1;bg;green;brightness;%d\a' "$g" > "$DEV"
printf '\033]6;1;bg;blue;brightness;%d\a' "$b"  > "$DEV"
echo "tab color -> $color (rgb $r,$g,$b) en $DEV"
