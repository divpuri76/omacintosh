#!/bin/bash
# Macarchy uninstaller. Also installed as `macarchy-uninstall`.
#
#   macarchy-uninstall        asks before each step (Return accepts the default)
#   macarchy-uninstall --yes  takes every default without asking
#
# Nothing of yours is deleted outright: replaced configs go to the Bin, and the
# apps themselves (AeroSpace, SketchyBar, JankyBorders, Ghostty) stay installed
# unless you choose to remove them.
set -uo pipefail

YES=0
[[ ${1:-} == --yes || ${1:-} == -y ]] && YES=1

STATE="$HOME/.local/state/macarchy"
BIN="$HOME/.local/bin"
TRASH="$HOME/.Trash/macarchy-uninstalled-$(date +%Y%m%d-%H%M%S)"
AGENT_LABEL="com.macarchy.restore"
AGENT="$HOME/Library/LaunchAgents/$AGENT_LABEL.plist"
CONFIGS=(aerospace sketchybar borders ghostty)

say() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }

# ask "Question?" Y|N  -> returns 0 for yes
ask() {
  local reply default="$2"
  if ((YES)); then [[ $default == Y ]]; return; fi
  local hint="[y/N]"; [[ $default == Y ]] && hint="[Y/n]"
  read -r -p "$1 $hint " reply </dev/tty || reply=""
  reply=${reply:-$default}
  [[ $reply =~ ^[Yy] ]]
}

to_trash() { # move a path to the Bin, keeping its name
  [[ -e $1 ]] || return 0
  mkdir -p "$TRASH"
  mv "$1" "$TRASH/"
}

echo "This removes Macarchy from your Mac."
ask "Continue?" Y || { echo "Nothing changed."; exit 0; }

# 1. Stop what Macarchy started
say "Stopping the login item, SketchyBar, JankyBorders and AeroSpace..."
launchctl bootout "gui/$(id -u)/$AGENT_LABEL" >/dev/null 2>&1 || true
rm -f "$AGENT"
brew services stop sketchybar >/dev/null 2>&1 || true
brew services stop borders >/dev/null 2>&1 || true
osascript -e 'quit app "AeroSpace"' >/dev/null 2>&1 || true

# 2. Configs: put back what you had before, or move Macarchy's to the Bin
backup=$(cat "$STATE/backup-path" 2>/dev/null || true)
if [[ -n $backup && -d $backup ]]; then
  if ask "Restore the configs you had before Macarchy (from ${backup/#$HOME/\~})?" Y; then
    for name in "${CONFIGS[@]}"; do
      to_trash "$HOME/.config/$name"
      [[ -e $backup/$name ]] && cp -R "$backup/$name" "$HOME/.config/"
    done
    [[ -f $backup/aerospace.toml.home ]] && cp "$backup/aerospace.toml.home" "$HOME/.aerospace.toml"
    to_trash "$backup"
    say "Restored your previous configs."
  fi
else
  if ask "Move Macarchy's configs (AeroSpace, SketchyBar, borders, Ghostty) to the Bin?" Y; then
    for name in "${CONFIGS[@]}"; do to_trash "$HOME/.config/$name"; done
  fi
fi

# 3. Theme files Macarchy wrote into other apps' folders
rm -f "$HOME/.config/ghostty/themes/macarchy" \
      "$HOME/.config/btop/themes/macarchy.theme" \
      "$HOME/.config/nvim/lua/plugins/macarchy-theme.lua"

# btop: go back to its default colours if it was using Macarchy's
if grep -qs '^color_theme = "macarchy"' "$HOME/.config/btop/btop.conf"; then
  sed -i '' 's/^color_theme = "macarchy"/color_theme = "Default"/' "$HOME/.config/btop/btop.conf"
fi

# 4. Commands and integrations
say "Removing the macarchy commands and Raycast scripts..."
rm -f "$BIN"/macarchy-theme "$BIN"/macarchy-menu "$BIN"/macarchy-keys "$BIN"/macarchy-keybindings \
      "$BIN"/macarchy-browser "$BIN"/macarchy-update
rm -rf "$HOME/.local/share/macarchy-raycast"

# 5. Downloaded themes and wallpapers
if ask "Delete the downloaded Omarchy themes and wallpapers (about 90 MB)?" Y; then
  rm -rf "$HOME/.local/share/macarchy-cache"
fi
if [[ -d $HOME/.local/share/macarchy-themes ]]; then
  rmdir "$HOME/.local/share/macarchy-themes" 2>/dev/null ||   # just remove it if it's empty
    { ask "Delete the community themes you installed?" N && rm -rf "$HOME/.local/share/macarchy-themes"; }
fi

# 6. The PATH line the installer added (only that exact line)
if grep -qs '# Added by Macarchy$' "$HOME/.zshrc"; then
  sed -i '' '/# Added by Macarchy$/d' "$HOME/.zshrc"
fi

# 7. Put the Dock back how it was
if [[ -f $STATE/dock-autohide-before ]]; then
  before=$(cat "$STATE/dock-autohide-before")
  if [[ $before == 1 ]]; then defaults write com.apple.dock autohide -bool true
  else defaults write com.apple.dock autohide -bool false; fi
  killall Dock 2>/dev/null || true
fi

# 8. The apps themselves (off by default: you may use them without Macarchy)
if ask "Also uninstall AeroSpace, SketchyBar and JankyBorders with Homebrew?" N; then
  brew uninstall --cask aerospace >/dev/null 2>&1 || true
  brew uninstall sketchybar borders >/dev/null 2>&1 || true
fi

rm -rf "$STATE"
rm -f "$BIN/macarchy-uninstall"

echo
say "Macarchy is removed."
[[ -d $TRASH ]] && echo "  Replaced configs are in the Bin: ${TRASH/#$HOME/\~}"
cat <<'EOF'
  Left as they are (change them by hand if you like):
  - your wallpaper and light/dark mode
  - System Settings changes you made yourself (menu bar, Mission Control shortcuts)
  - the Raycast script directory entry (remove it in Raycast > Settings > Script Commands)
  - your Macarchy folder (the cloned repo); delete it whenever you like
EOF
