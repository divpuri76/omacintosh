#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Omacintosh Theme
# @raycast.mode compact
# @raycast.packageName Omacintosh
# @raycast.icon 🎨
# @raycast.argument1 { "type": "dropdown", "placeholder": "Theme", "data": [{"title":"Tokyo Night","value":"tokyo-night"}] }
# @raycast.description Switch terminal, bar, borders, wallpaper and more to an Omarchy theme
#
# The theme list above is rewritten by omac-theme whenever themes are
# installed, removed or updated, so it always matches what you have.

"$HOME/.local/bin/omac-theme" set "$1" 2>&1 | tail -1
