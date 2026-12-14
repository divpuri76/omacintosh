# Omacintosh

**Every [Omarchy](https://omarchy.org) theme on macOS, with Omarchy-style tiling, using standard tools.**

Omacintosh gives a Mac the look and feel of Omarchy: keyboard-driven tiling, a slim top bar, a coloured border on the focused window, and one command that switches your whole desktop to any Omarchy theme: terminal, bar, border, wallpaper and light/dark mode together.

- **All of Omarchy's themes**, pulled straight from Omarchy and kept up to date, plus community themes by URL.
- **Standard, well-known apps:** [AeroSpace](https://github.com/nikitabobko/AeroSpace), [SketchyBar](https://github.com/FelixKratz/SketchyBar), [JankyBorders](https://github.com/FelixKratz/JankyBorders) and [Ghostty](https://ghostty.org). Nothing to compile.
- **Kind to non-US keyboards:** ⌥ 2 and ⌥ 3 still type € and #, and ⌥ + arrow keys still jump by word.
- **Light touch:** nothing runs as root, no keyboard drivers, and your shell setup is left alone.
- **Launcher-agnostic:** everything works from the keyboard and the terminal. Raycast support is included but optional.
- **Safe to try:** updates never overwrite your configs, and uninstalling puts back what you had.

> Omacintosh is an unofficial, independent project. It isn't affiliated with Omarchy or Basecamp; it uses Omarchy's MIT-licensed theme files.

## Requirements

- macOS 14 or later. Tested on macOS 26 (Tahoe) on Apple Silicon. Intel Macs should work but are untested.
- [Homebrew](https://brew.sh)

The installer adds the rest with Homebrew (see `Brewfile`):

| App | What it's for |
|---|---|
| AeroSpace | Tiling windows and workspaces |
| SketchyBar | The top bar with workspace numbers |
| JankyBorders | The coloured border on the focused window |
| Ghostty | Terminal; also shows the cheat sheet and theme picker |
| CaskaydiaMono Nerd Font | Omarchy's font |
| bash, git, fzf | The theme command (macOS's own bash is too old), downloads, and the picker |

**Optional**, themed automatically if installed: Neovim with [LazyVim](https://www.lazyvim.org), [btop](https://github.com/aristocratos/btop), [Rex](https://www.superlogical.com), and [Raycast](https://www.raycast.com).

## Install

```sh
git clone https://github.com/divpuri76/omacintosh.git ~/.local/share/omacintosh
cd ~/.local/share/omacintosh && ./install.sh
```

Then follow the few steps the installer prints at the end. macOS doesn't let a script grant permissions or change keyboard shortcuts for you.

Running `./install.sh` again is safe: it keeps your config edits.

### What the installer changes

- Installs the apps in `Brewfile`. Apps you already have are not upgraded.
- **Backs up** any existing AeroSpace, SketchyBar, JankyBorders and Ghostty configs to `~/.config/omacintosh-backup-<date>`, then installs Omacintosh's.
- Copies the `omac-*` commands into `~/.local/bin`, and adds that folder to your `PATH` in `~/.zshrc` if it isn't there already. That's one line, marked `# Added by Omacintosh`.
- Sets the Dock to hide automatically. It remembers your previous setting, and the uninstaller restores it.
- Adds a small login item that reapplies your theme and wallpaper after a restart.
- Downloads Omarchy's theme files and wallpapers (about 90 MB) to `~/.local/share/omacintosh-cache`.

## Keyboard shortcuts

Option (⌥) plays Omarchy's Super key. Workspaces use Ctrl, so ⌥ 2 (€) and ⌥ 3 (#) still type on UK and other non-US keyboards, and ⌥ + arrow keys still jump by word. **Press ⌥ K any time for the full list.** It reads your config live, so it shows your own changes too.

| Keys | Does |
|---|---|
| ⌥ Return | New terminal (Ghostty) |
| ⌥ ⇧ Return | New window in your default browser |
| ⌥ W / F / T | Close / full screen / float or tile the window |
| ⌥ / | Switch the split between side by side and stacked |
| ⌥ H J U L | Focus left / down / up / right |
| ⌥ ⇧ H J U L | Move the window left / down / up / right |
| ⌥ − / = | Shrink / grow the window |
| ⌃ 1–5 | Go to workspace 1–5 |
| ⌃ ⇧ 1–5 | Move the window to workspace 1–5 and follow it |
| ⌥ Tab | Previous workspace |
| ⌥ ⇧ T | Theme picker |
| ⌥ ⌃ Space | Next wallpaper |
| ⌥ K | Cheat sheet |

Change anything in `~/.config/aerospace/aerospace.toml`. The bottom of that file shows how to send apps to their own workspaces.

## Themes

```sh
omac-theme                  # pick from a menu (same as ⌥ ⇧ T)
omac-theme set catppuccin   # switch directly
omac-theme list             # all themes, * marks the current one
omac-theme bg               # next wallpaper (same as ⌥ ⌃ Space)
omac-theme install https://github.com/someone/omarchy-something-theme
omac-theme remove something
```

A switch updates Ghostty, SketchyBar, the window border, the wallpaper and macOS light/dark mode. It also updates btop, Neovim (LazyVim) and Rex when they're installed.

**Community themes:** browse [omarchytheme.com](https://omarchytheme.com) or the [Omarchy manual's extra themes](https://learn.omacom.io/2/the-omarchy-manual/90/extra-themes), then install by URL. As in Omarchy, only a community theme's **colours** are used. Any files in it that can run code (Neovim plugins, terminal configs) are ignored, and Omarchy's own templates are used instead.

**Ghostty note:** a Ghostty window updates straight away if it's in front. A window that was hidden or covered at the time, for example by Raycast or by being on another workspace, catches up when you next switch workspace. Pressing ⌘ ⇧ , in it also works.

**Rex:** Rex follows theme switches while it's open, with **Settings → Rex Server → Remote Control** turned on.

## Launchers: Raycast, Alfred, or none

You don't need a launcher. ⌥ ⇧ T (theme picker), ⌥ ⌃ Space (next wallpaper) and ⌥ K (cheat sheet) work on their own.

- **Raycast (optional):** add `~/.local/share/omacintosh-raycast` in **Raycast → Settings → Script Commands → Add Script Directory**. You get *Omacintosh Theme* (a dropdown of your themes, kept in sync automatically), *Omacintosh Next Background* and *Omacintosh Keybindings*.
- **Alfred:** a workflow is planned. Until then, the keyboard shortcuts above do the same job. Alfred workflows need Alfred's paid Powerpack.

## Updating

```sh
omac-update          # pull the latest Omacintosh and Omarchy themes
omac-update --check  # just say whether there's anything new
```

Your configs are never overwritten. If Omacintosh's defaults have changed, you're told which, with the command to compare them. Nothing checks for updates in the background.

## Uninstalling

```sh
omac-uninstall
```

It asks before each step. It stops the services and login item, restores the configs you had before Omacintosh (or moves Omacintosh's to the Bin), removes the commands, and puts the Dock back how it was. The apps themselves stay installed unless you choose to remove them. Use `omac-uninstall --yes` to accept every default.

## Permissions

| Permission | Asked by | Why | Without it |
|---|---|---|---|
| Accessibility | AeroSpace | Moving, resizing and focusing windows | Nothing tiles |
| Automation (System Events) | the theme command, the login item | Setting the wallpaper and light/dark mode | The wallpaper and appearance don't change; everything else does |
| Automation (Safari) | the browser shortcut | Opening a new Safari window | ⌥ ⇧ Return still opens Safari, but not a new window |
| Login item | the installer | Reapplying your theme after a restart | Run `omac-theme restore` after a restart |

Omacintosh never uses `sudo` and runs nothing as root. It only connects to the internet to download from GitHub (Omarchy's themes, wallpapers and any community themes you install), and only when you install, update or add a theme.

## How it compares

- **[Omarchy](https://omarchy.org)** is the real thing: a Linux distribution built on Arch and Hyprland. Omacintosh borrows its look, themes and keyboard-driven feel for macOS.
- **Other Omarchy-on-Mac projects** mostly ship their own copies of Omarchy's themes. Omacintosh downloads them from Omarchy itself, so new themes and fixes arrive through `omac-update`, and any community theme installs by URL.
- **[omacosy](https://github.com/paulsp94/omacosy)** goes further towards the full Omarchy experience. It has its own compiled bar, borders, gestures and workspace overview, and a real Super key through Karabiner. Omacintosh is the lighter option: standard apps, every Omarchy theme, and nothing that needs root.

## Credits

- [Omarchy](https://github.com/basecamp/omarchy) by Basecamp (MIT): theme palettes, templates and wallpapers, downloaded at install time
- [AeroSpace](https://github.com/nikitabobko/AeroSpace), [SketchyBar](https://github.com/FelixKratz/SketchyBar), [JankyBorders](https://github.com/FelixKratz/JankyBorders), [Ghostty](https://ghostty.org)

## Licence

MIT. See [LICENSE](LICENSE).
