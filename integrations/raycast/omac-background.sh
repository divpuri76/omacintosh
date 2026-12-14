#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Omacintosh Next Background
# @raycast.mode compact
# @raycast.packageName Omacintosh
# @raycast.icon 🖼️
# @raycast.description Cycle to the next wallpaper in the current theme

"$HOME/.local/bin/omac-theme" bg 2>&1 | tail -1
