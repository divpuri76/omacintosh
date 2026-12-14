#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Macarchy Next Background
# @raycast.mode compact
# @raycast.packageName Macarchy
# @raycast.icon 🖼️
# @raycast.description Cycle to the next wallpaper in the current theme

"$HOME/.local/bin/macarchy-theme" bg 2>&1 | tail -1
