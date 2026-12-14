#!/bin/bash
# Highlight the focused workspace number in the bar, in the current theme's colours
ACCENT=0xff7aa2f7
MUTED=0xff565f89
COLORS="${CONFIG_DIR:-$HOME/.config/sketchybar}/colors.sh"
# shellcheck source=/dev/null
[ -f "$COLORS" ] && source "$COLORS"

FOCUSED="${FOCUSED_WORKSPACE:-$(aerospace list-workspaces --focused)}"

if [ "$1" = "$FOCUSED" ]; then
  sketchybar --set "$NAME" label.color=$ACCENT
else
  sketchybar --set "$NAME" label.color=$MUTED
fi
