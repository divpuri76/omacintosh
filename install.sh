#!/bin/bash
# Macarchy installer. Run it from the cloned repo:
#
#   ./install.sh                  install, or re-run safely (keeps your config edits)
#   ./install.sh --reset-configs  also replace your configs with Macarchy's defaults
#   ./install.sh --update         used by macarchy-update: refresh commands, keep configs
#
# What it changes is listed in the README under "What the installer changes".
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
MODE="install"
case "${1:-}" in
  "") ;;
  --update) MODE="update" ;;
  --reset-configs) MODE="reset" ;;
  -h|--help) sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
  *) echo "Unknown option: $1 (try --help)" >&2; exit 1 ;;
esac

STATE="$HOME/.local/state/macarchy"
BIN="$HOME/.local/bin"
RAYCAST_DIR="$HOME/.local/share/macarchy-raycast"
AGENT_LABEL="com.macarchy.restore"
AGENT="$HOME/Library/LaunchAgents/$AGENT_LABEL.plist"
CONFIGS=(aerospace sketchybar borders ghostty)

bold() { printf '\033[1m%s\033[0m\n' "$*"; }
say()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mWarning:\033[0m %s\n' "$*" >&2; }

# ---------- checks ----------

[[ $(uname -s) == Darwin ]] || { echo "Macarchy is for macOS." >&2; exit 1; }

if ! command -v brew >/dev/null 2>&1; then
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    [[ -x $b ]] && eval "$("$b" shellenv)" && break
  done
fi
command -v brew >/dev/null 2>&1 || {
  echo "Macarchy needs Homebrew. Install it from https://brew.sh, then run ./install.sh again." >&2
  exit 1
}

[[ $(uname -m) == arm64 ]] || warn "Macarchy is tested on Apple Silicon. Intel Macs should work but are untested."

mkdir -p "$STATE" "$BIN"
echo "$HERE" >"$STATE/repo-path"

# ---------- steps ----------

install_packages() {
  say "Installing apps with Homebrew (already-installed ones are skipped)..."
  brew bundle --file="$HERE/Brewfile" --no-upgrade
}

install_commands() {
  say "Installing macarchy commands into ~/.local/bin..."
  # Copied rather than linked, so they work wherever the repo lives
  for f in "$HERE"/bin/macarchy-*; do
    cp "$f" "$BIN/"
    chmod +x "$BIN/$(basename "$f")"
  done
  cp "$HERE/uninstall.sh" "$BIN/macarchy-uninstall"
  chmod +x "$BIN/macarchy-uninstall"
}

ensure_path() {
  local zshrc="$HOME/.zshrc"
  if ! grep -qs '\.local/bin' "$zshrc"; then
    say "Adding ~/.local/bin to your PATH in ~/.zshrc..."
    echo 'export PATH="$HOME/.local/bin:$PATH"  # Added by Macarchy' >>"$zshrc"
  fi
}

install_configs() {
  local backup="" reset_backup="" name src dest
  for name in "${CONFIGS[@]}"; do
    src="$HERE/config/$name"
    dest="$HOME/.config/$name"

    # A re-run keeps your edits, unless you asked for --reset-configs
    if [[ -f $STATE/configs-installed && $MODE != reset ]]; then
      continue
    fi

    if [[ -e $dest ]]; then
      if [[ $MODE == reset ]]; then
        # Resetting: keep a copy of your current (possibly edited) configs
        reset_backup="${reset_backup:-$HOME/.config/macarchy-reset-backup-$(date +%Y%m%d-%H%M%S)}"
        mkdir -p "$reset_backup"
        cp -R "$dest" "$reset_backup/"
      elif [[ ! -f $STATE/backup-path ]]; then
        # First install: back up whatever was there before Macarchy, once
        backup="${backup:-$HOME/.config/macarchy-backup-$(date +%Y%m%d-%H%M%S)}"
        mkdir -p "$backup"
        cp -R "$dest" "$backup/"
      fi
    fi
    mkdir -p "$dest"
    cp -R "$src/." "$dest/"
  done

  # AeroSpace refuses to start if it finds two config files
  if [[ -f $HOME/.aerospace.toml ]]; then
    backup="${backup:-$HOME/.config/macarchy-backup-$(date +%Y%m%d-%H%M%S)}"
    mkdir -p "$backup"
    mv "$HOME/.aerospace.toml" "$backup/aerospace.toml.home"
  fi

  if [[ -n $backup && ! -f $STATE/backup-path ]]; then
    echo "$backup" >"$STATE/backup-path"
    say "Your previous configs are backed up in ${backup/#$HOME/\~}"
  fi

  [[ -n $reset_backup ]] && say "Your previous configs are saved in ${reset_backup/#$HOME/\~}"
  chmod +x "$HOME/.config/sketchybar/sketchybarrc" "$HOME/.config/sketchybar/plugins/"*.sh "$HOME/.config/borders/bordersrc"
  touch "$STATE/configs-installed"
}

# Point out default configs that changed upstream, without touching yours
report_config_changes() {
  local name changed=()
  for name in "${CONFIGS[@]}"; do
    diff -rq -x colors.sh -x themes "$HERE/config/$name" "$HOME/.config/$name" >/dev/null 2>&1 || changed+=("$name")
  done
  if ((${#changed[@]})); then
    echo
    bold "These configs differ from Macarchy's current defaults (yours were kept):"
    for name in "${changed[@]}"; do
      echo "  $name    compare with:  diff -ru ~/.config/$name \"$HERE/config/$name\""
    done
    echo "  To take all the new defaults: ./install.sh --reset-configs (your current ones are backed up first)"
  fi
}

install_integrations() {
  mkdir -p "$RAYCAST_DIR"
  cp "$HERE"/integrations/raycast/*.sh "$RAYCAST_DIR/"
  chmod +x "$RAYCAST_DIR"/*.sh
}

install_login_item() {
  mkdir -p "$(dirname "$AGENT")"
  launchctl bootout "gui/$(id -u)/$AGENT_LABEL" >/dev/null 2>&1 || true
  cp "$HERE/launchagent/$AGENT_LABEL.plist" "$AGENT"
  launchctl bootstrap "gui/$(id -u)" "$AGENT" >/dev/null 2>&1 || true
}

macos_tweaks() {
  # Hide the Dock, remembering how it was so the uninstaller can put it back
  if [[ ! -f $STATE/dock-autohide-before ]]; then
    defaults read com.apple.dock autohide 2>/dev/null >"$STATE/dock-autohide-before" || echo 0 >"$STATE/dock-autohide-before"
  fi
  defaults write com.apple.dock autohide -bool true
  killall Dock 2>/dev/null || true
}

start_services() {
  say "Starting SketchyBar, JankyBorders and AeroSpace..."
  brew services restart sketchybar >/dev/null
  brew services restart borders >/dev/null
  open -a AeroSpace || warn "Couldn't open AeroSpace. Open it from Applications."
}

apply_theme() {
  if [[ -n $("$BIN/macarchy-theme" current) ]]; then
    "$BIN/macarchy-theme" restore
  else
    say "Downloading Omarchy's themes and wallpapers (one-off, about 90 MB)..."
    "$BIN/macarchy-theme" set tokyo-night
  fi
  "$BIN/macarchy-theme" refresh-integrations
}

next_steps() {
  echo
  bold "Macarchy is installed. A few one-off steps macOS doesn't let a script do:"
  cat <<EOF
  1. Allow AeroSpace in System Settings > Privacy & Security > Accessibility.
  2. Turn off "Switch to Desktop 1, 2, 3…" in System Settings > Keyboard >
     Keyboard Shortcuts > Mission Control (Macarchy uses Ctrl+1–5).
  3. Hide the menu bar: System Settings > Menu Bar > "Automatically hide and
     show the menu bar" > Always.
  4. Optional, Raycast: Settings > Script Commands > Add Script Directory >
     ${RAYCAST_DIR/#$HOME/\~}

Then press ⌥ K for your shortcuts, or ⌥ ⇧ T to pick a theme.
Open a new terminal so the macarchy commands are on your PATH.
EOF
}

# ---------- run ----------

if [[ $MODE == update ]]; then
  install_packages
  install_commands
  install_integrations
  install_login_item
  "$BIN/macarchy-theme" update
  report_config_changes
  echo
  bold "Macarchy is up to date."
  exit 0
fi

install_packages
install_commands
ensure_path
install_configs
install_integrations
install_login_item
macos_tweaks
start_services
apply_theme
next_steps
