# 🪟 Omarchy

> Custom Omarchy configuration (bar, lock screen, themes, hooks, branding)
> plus the Hyprland and starship configs that go with it.

## 📁 What's here

```
.config/
├── omarchy/
│   ├── shell.json                    # Bar layout (custom bocha13.bar, glassy), hidden dock,
│   │                                 # bocha13.lock replacing the stock lock, idle timings
│   ├── shell.toml                   # Font base size (14)
│   ├── defaults/agent               # opencode as the default agent
│   ├── plugins/
│   │   ├── bocha13.bar/             # Custom bar plugin (clone of omarchy.bar, tweaked)
│   │   └── bocha13.lock/             # Custom lock screen plugin
│   ├── hooks/theme-set.d/10-owe-sync # Pings the owed daemon to refresh on theme change
│   ├── themes/                       # Custom themes: material-gruvbox, lakes-and-light
│   └── branding/                     # Custom About / screensaver text
├── hypr/                             # Hyprland config: bindings, input, autostart, look & feel
│                                     # (hyprland.lua includes a temporary upstream patch, see Notes)
└── starship.toml                     # Prompt config
```

## 🚀 Restoring on a fresh Omarchy install

Everything under `.config/` maps 1:1 onto `~/.config/`.

**Step 0:** Finish Omarchy's first-run setup first (it writes default configs
into `~/.config` and would overwrite files copied too early).

**Step 1:** Copy the files over the defaults:

```bash
cp -a ~/myDotFiles/omarchy/.config/omarchy/. ~/.config/omarchy/
cp -a ~/myDotFiles/omarchy/.config/hypr/. ~/.config/hypr/
cp -a ~/myDotFiles/omarchy/.config/starship.toml ~/.config/
```

**Step 2:** Activate. A plain copy is not enough for some pieces:

```bash
# Re-install the hook (cp doesn't set the executable bit)
omarchy hook install theme-set ~/myDotFiles/omarchy/.config/omarchy/hooks/theme-set.d/10-owe-sync

# Re-apply the theme so terminal/app colors get regenerated from it
omarchy theme set material-gruvbox

# Pick up shell.json, shell.toml and the plugins
omarchy restart shell

# Hyprland auto-reloads on save, but validate after a restore
hyprctl reload && hyprctl configerrors
```

If anything still looks off, logging out and back in applies everything cleanly.

## 🔄 Updating this backup

Changes live in `~/.config/omarchy` first (the shell and plugins hot-reload
there). Re-copy them here after tweaking:

```bash
cp -a ~/.config/omarchy/shell.json ~/.config/omarchy/shell.toml ~/myDotFiles/omarchy/.config/omarchy/
cp -a ~/.config/omarchy/defaults/. ~/myDotFiles/omarchy/.config/omarchy/defaults/
cp -a ~/.config/omarchy/plugins/bocha13.bar ~/.config/omarchy/plugins/bocha13.lock ~/myDotFiles/omarchy/.config/omarchy/plugins/
cp -a ~/.config/omarchy/hooks/theme-set.d/10-owe-sync ~/myDotFiles/omarchy/.config/omarchy/hooks/theme-set.d/
cp -a ~/.config/omarchy/themes/. ~/myDotFiles/omarchy/.config/omarchy/themes/
cp -a ~/.config/omarchy/branding/. ~/myDotFiles/omarchy/.config/omarchy/branding/

# Hyprland + prompt
cp -a ~/.config/hypr/{autostart,bindings,hyprland,input,looknfeel,monitors}.lua \
  ~/myDotFiles/omarchy/.config/hypr/
cp -a ~/.config/starship.toml ~/myDotFiles/omarchy/.config/starship.toml
```

## 🚫 Intentionally not backed up

- `shell.json.bak.*`, `themed/` sample files — upgrade leftovers, not config
- `hooks/*.sample`, `setup-agent.hook` — stock Omarchy files, recreated on
  install/update
- `extensions/` (`menu.sh`, `omarchy-menu.jsonc`) — stock templates with no
  active customization; copy them here too if you ever add menu entries

## ⚠️ Notes

- **`hyprland.lua` contains a temporary local patch** for the omarchy
  FALLBACK-workspaces bug (upstream PR #19641). DELETE that block after an
  omarchy update that ships the fix — the block itself says so.
- **Monitor scale/arrangement is not in these dotfiles.** It's set from the
  top-bar monitor panel and saved in `~/.local/state/omarchy/monitors/settings`.
  `monitors.lua` is currently the stock template. To pin a monitor setup in
  dotfiles across machines instead, set `omarchy_monitor_panel_settings = false`
  and configure monitors explicitly in `monitors.lua`.
- `omarchy refresh shell` / `omarchy reinstall configs` reset config to
  defaults (with a backup) — re-run the restore steps afterwards.
- These files are from an older install than a fresh ISO may ship. If a newer
  Omarchy changed the shell.json format, restoring an old file skips its
  migrations — if the bar or lock misbehaves, compare against
  `/usr/share/omarchy/config/omarchy/` and re-apply the custom bits.
