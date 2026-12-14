#!/bin/bash
# Battery % in the bar — hides itself on Macs without a battery
PCT=$(pmset -g batt | grep -Eo "[0-9]+%" | cut -d% -f1)

if [ -z "$PCT" ]; then
  sketchybar --set "$NAME" drawing=off
  exit 0
fi

if pmset -g batt | grep -q "AC Power"; then ICON="󰂄"; else ICON="󰁹"; fi
sketchybar --set "$NAME" icon="$ICON" label="${PCT}%"
