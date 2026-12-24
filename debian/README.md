# Debian 14 Hyprland

Standalone Hyprland desktop translated from the live Omarchy install
(`material-gruvbox`, top bar, gaps off, opaque windows, US + US-intl).
It does not install Omarchy and does not call `omarchy-*`.

Omarchy's bar, lock screen, notifications, and OSD are one Quickshell
process. This folder does the same. The Omarchy plugin host
(`/usr/share/omarchy/shell`, including `bocha13.bar` and `bocha13.lock`)
is Omarchy's application and calls `omarchy-*` all the way through, so it
is not copied. The Quickshell config in `.config/quickshell/` is the
recreation of that shell, and `bin/desk` is the recreation of the scripts
it calls. The original files stay in [`../omarchy`](../omarchy).

Neovim, tmux, and the wallpaper live in the sibling folders `../nvim`,
`../tmux`, and `../wallpapers`. This folder is only the desktop session.

Debian 14 is not released yet. Package names below are the Debian names
(trixie / testing). Recheck them on the day you install.

## Install

On the Debian machine, after the packages below are installed:

```bash
cd ~/myDotFiles/debian
./install.sh
```

The script symlinks this tree into `$HOME`. It refuses to run if
`/usr/share/omarchy` exists, so it will not overwrite the Omarchy machine
you copied this from. Pass `--force` only if you mean to.

Then add one line to `~/.bashrc`:

```bash
source ~/myDotFiles/debian/bash/bashrc
```

Log in to the **Hyprland** session from the display manager, or from a tty:

```bash
Hyprland
```

Check the config after the first login:

```bash
hyprctl reload && hyprctl configerrors
```

Wallpaper is linked to `~/.local/share/backgrounds/1-grubox.jpg` from
`../wallpapers/1-grubox.jpg`. The Quickshell background and lock both use it.

Quickshell is not packaged for Debian. After `install.sh`:

```bash
./scripts/install-quickshell.sh
sudo install -m 0644 etc/pam.d/desk-lock /etc/pam.d/desk-lock
```

The PAM file is what the lock screen authenticates against. Without it,
Super+Ctrl+L cannot check your password.

## Dependencies

Required for the session to come up:

```bash
sudo apt install \
  hyprland xdg-desktop-portal-hyprland xdg-desktop-portal-gtk \
  grim slurp wl-clipboard \
  wireplumber pipewire pipewire-pulse \
  polkitd hyprpolkitagent \
  qt6-wayland qt6-declarative-dev \
  foot kitty \
  libnotify-bin jq brightnessctl playerctl \
  network-manager bluez pavucontrol \
  nautilus gnome-calculator \
  fonts-jetbrains-mono papirus-icon-theme adwaita-icon-theme
```

Quickshell's own build dependencies are installed by
`scripts/install-quickshell.sh`. `hyprpolkitagent` may be named
`polkit-kde-agent-1` instead. `desk polkit` tries both.

Optional, matching a specific Omarchy feature:

| Package | What breaks without it |
| --- | --- |
| `cliphist` | Super+Ctrl+V clipboard history. Often not in Debian; build from [sentriz/cliphist](https://github.com/sentriz/cliphist) if you want it |
| `wf-recorder` | Alt+Print screen recording |
| `hyprpicker` | Super+Print color picker |
| `tesseract-ocr` | Super+Ctrl+Print OCR |
| `blueman` | Clicking the bluetooth label |
| `network-manager-gnome` | `nm-connection-editor` from the network label |
| `starship` | Prompt. `apt install starship`, or the upstream install script |
| `btop` | Super+Shift+T |
| ghostty | Preferred terminal. Not in Debian. `desk terminal` falls back to foot, then kitty, then alacritty |
| brave | Preferred browser. Not in Debian. Falls back to Chrome, then Firefox |

Font: JetBrainsMono Nerd Font is what the bar, lock screen, and terminals
ask for. `fonts-jetbrains-mono` has no icons. Drop the Nerd Font into
`~/.local/share/fonts` and run `fc-cache -f` if you want the volume glyphs.
Text labels on the bar do not need it.

Cursor size is 24, theme Adwaita. Icon theme Papirus-Dark.

## Where each file goes

`./install.sh` links these. Paths are relative to this `debian/` folder
and land in `$HOME` at the same path under `.config`, except the script
and the bash snippet.

| In this repo | Installed to | Role |
| --- | --- | --- |
| `.config/hypr/hyprland.conf` | `~/.config/hypr/hyprland.conf` | Main config. Sources the files below |
| `.config/hypr/monitors.conf` | `~/.config/hypr/monitors.conf` | Outputs. Generic `preferred` line, plus the current LG UltraGear line commented out |
| `.config/hypr/env.conf` | `~/.config/hypr/env.conf` | Wayland environment for the session |
| `.config/hypr/input.conf` | `~/.config/hypr/input.conf` | `us,us` / `,intl`, compose on Caps, repeat 40/250, touchpad |
| `.config/hypr/look.conf` | `~/.config/hypr/look.conf` | Gaps 0, border `#ebdbb2`, animations, gestures, Quake console |
| `.config/hypr/rules.conf` | `~/.config/hypr/rules.conf` | Opaque windows, Steam, Battle.net login, PiP, portals |
| `.config/hypr/binds.conf` | `~/.config/hypr/binds.conf` | Keybinds. Cheat sheet in `KEYBINDS.md` |
| `.config/hypr/autostart.conf` | `~/.config/hypr/autostart.conf` | Starts Quickshell (`desk shell`), polkit, clipboard watcher |
| `.config/hypr/KEYBINDS.md` | `~/.config/hypr/KEYBINDS.md` | Shown by Super+K |
| `.config/quickshell/shell.qml` | `~/.config/quickshell/shell.qml` | Quickshell entry. `qs` loads this |
| `.config/quickshell/Bar.qml` | `~/.config/quickshell/Bar.qml` | Top bar from `shell.json` |
| `.config/quickshell/Background.qml` | `~/.config/quickshell/Background.qml` | Wallpaper layer |
| `.config/quickshell/Lock.qml` | `~/.config/quickshell/Lock.qml` | Session lock (PAM `desk-lock`) |
| `.config/quickshell/Notifications.qml` | `~/.config/quickshell/Notifications.qml` | Notification daemon |
| `.config/quickshell/Osd.qml` | `~/.config/quickshell/Osd.qml` | Volume and brightness OSD |
| `.config/quickshell/Launcher.qml` | `~/.config/quickshell/Launcher.qml` | Super+Space |
| `.config/quickshell/PowerMenu.qml` | `~/.config/quickshell/PowerMenu.qml` | Super+Escape |
| `.config/quickshell/ClipboardPanel.qml` | `~/.config/quickshell/ClipboardPanel.qml` | Super+Ctrl+V |
| `etc/pam.d/desk-lock` | `/etc/pam.d/desk-lock` | Copied by hand with `sudo install`, not by `install.sh` |
| `scripts/install-quickshell.sh` | not installed | Builds Quickshell into `~/.local` |
| `.config/ghostty/config` | `~/.config/ghostty/config` | Terminal, palette inlined |
| `.config/foot/foot.ini` | `~/.config/foot/foot.ini` | Fallback terminal |
| `.config/alacritty/alacritty.toml` | `~/.config/alacritty/alacritty.toml` | Fallback terminal |
| `.config/kitty/kitty.conf` | `~/.config/kitty/kitty.conf` | Fallback terminal |
| `.config/btop/btop.conf` | `~/.config/btop/btop.conf` | Points at the theme below |
| `.config/btop/themes/material-gruvbox.theme` | `~/.config/btop/themes/material-gruvbox.theme` | Copied from the active Omarchy theme |
| `.config/starship.toml` | `~/.config/starship.toml` | Prompt |
| `.config/gtk-3.0/settings.ini` | `~/.config/gtk-3.0/settings.ini` | Dark GTK, Papirus, cursor 24 |
| `.config/gtk-4.0/settings.ini` | `~/.config/gtk-4.0/settings.ini` | Same for GTK 4 |
| `.config/fontconfig/conf.d/10-desktop.conf` | `~/.config/fontconfig/conf.d/10-desktop.conf` | Prefer JetBrains Mono for monospace |
| `.config/environment.d/70-hyprland.conf` | `~/.config/environment.d/70-hyprland.conf` | A few variables for systemd user services |
| `bin/desk` | `~/.local/bin/desk` | Scripts the binds call |
| `bin/desk-weather` | `~/.local/bin/desk-weather` | Bar weather, to the right of the clock. `set <place>`, `status`, `clear` |
| `bash/bashrc` | sourced from `~/.bashrc`, not copied over it | Aliases, `nic`, starship. No secrets |

`install.sh` also links the wallpaper to
`~/.local/share/backgrounds/1-grubox.jpg`.

## What was carried over

From `~/.config/hypr` and the Omarchy defaults those files load:

- Gaps 0, no rounding, no shadows, no inactive dim, active border `#ebdbb2`
- Scrolling layout column width 0.5 (default layout is still dwindle; Super+L cycles)
- Animations and curves from Omarchy's `looknfeel.lua`, workspace animation off
- Keyboard `us` + `us(intl)`, Caps as compose, repeat 40 / 250, numlock on
- Touchpad clickfinger and scroll factor 0.4; Ghostty scrolls slower than other terminals
- XWayland zero scaling
- Windows fully opaque
- Steam floats except the main window; Proton games float and inhibit idle
- Battle.net launcher floats; the "Battle.net Login" window is floated and centered
- Super+Shift+K switches layout on `adv360-pro-keyboard`
- Idle: screen blanks at 150s, lock at 300s, both inside Quickshell
- Bar: top, clock `Thursday 14:41` (click for the long date), workspaces on the left, tray / bluetooth / network / audio / power on the right, dock off. Drawn by Quickshell, not Waybar
- material-gruvbox colors (`#1d2021`, `#ebdbb2`, accent `#7daea3`)
- Starship prompt, ghostty keybinds, btop theme

## What is not here, and why

- The Omarchy shell host and its plugins (`bocha13.bar`, `bocha13.lock`, weather, agents, emoji, reminders). They import `qs.Commons` and call `omarchy-*`. The Quickshell files here reimplement the bar, lock, notifications, OSD, launcher, and power menu instead of shipping that host.
- Omarchy menus that have no Debian equivalent (theme picker, capture menu, emoji picker, reminders, weather, agents). Super+Space is the Quickshell launcher. Super+Escape is the Quickshell power menu.
- Per-monitor workspaces 1–10. This install has one monitor, so workspaces are global. The monitor-workspaces helper is 700 lines of Omarchy Lua.
- `omarchy:shift_caps_compose`. That XKB option ships in Omarchy's `/etc/xkb`. Caps Lock is compose (`compose:caps`), which is what `input.lua` sets. Left Alt + Right Alt still switches layout.
- Theme switching, hooks, and `omarchy theme set`. Colors are written into the files.
- The second theme, `lakes-and-light`, is unused. It remains under `../omarchy`.
- Monitor scale from the Omarchy monitor panel. Uncomment the LG UltraGear line in `monitors.conf` to pin this machine. On another machine leave the generic line.
- `~/.bashrc` secrets and machine paths (database DSNs, nvm, pico). Not copied.

## `desk`

One script, `~/.local/bin/desk`, replaces the Omarchy commands the binds used:

```text
desk shell|terminal|browser|files|editor|calc|launcher|powermenu|keybinds
desk lock|polkit|cliphist|clipboard
desk screenshot [full]|record|ocr|color
desk volume up|down|mute|up-precise|down-precise|next-output
desk mic|brightness up|down|media play|next|prev
desk opacity|gaps|layout [back]|zoom in|reset|pop|close-all|touchpad
desk shortcut copy|paste|cut|select-all
```

Super+C/V/X/A send Ctrl+C/V/X/A, or Ctrl+Shift+C/V in a terminal, same idea
as Omarchy's universal clipboard binds.
