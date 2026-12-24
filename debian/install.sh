#!/usr/bin/env bash
# Link this folder into $HOME. Safe to re-run.
# Refuses to run on an Omarchy machine unless --force is passed, because
# linking would replace the live ~/.config/hypr used by Omarchy.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FORCE=0
[[ "${1:-}" == "--force" ]] && FORCE=1

if [[ -d /usr/share/omarchy && "$FORCE" -eq 0 ]]; then
  echo "Refusing to install: /usr/share/omarchy exists."
  echo "This machine is running Omarchy. Linking would replace ~/.config/hypr."
  echo "Run this on the Debian install, or pass --force if you really mean it."
  exit 1
fi

link() {
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  if [[ -e "$dest" && ! -L "$dest" ]]; then
    local bak="${dest}.bak.$(date +%s)"
    echo "backup $dest -> $bak"
    mv "$dest" "$bak"
  fi
  ln -sfn "$src" "$dest"
  echo "link   $dest"
}

mkdir -p "$HOME/.config" "$HOME/.local/bin" "$HOME/.local/share/backgrounds" "$HOME/.local/share/fonts"

for dir in hypr quickshell ghostty foot alacritty kitty btop gtk-3.0 gtk-4.0 fontconfig environment.d; do
  link "$ROOT/.config/$dir" "$HOME/.config/$dir"
done

link "$ROOT/.config/starship.toml" "$HOME/.config/starship.toml"
chmod +x "$ROOT/install.sh" "$ROOT/scripts/install-quickshell.sh"
for bin in "$ROOT"/bin/*; do
  [ -f "$bin" ] || continue
  chmod +x "$bin"
  link "$bin" "$HOME/.local/bin/$(basename "$bin")"
done

if [[ -f "$ROOT/../wallpapers/1-grubox.jpg" ]]; then
  ln -sfn "$ROOT/../wallpapers/1-grubox.jpg" "$HOME/.local/share/backgrounds/1-grubox.jpg"
  echo "link   $HOME/.local/share/backgrounds/1-grubox.jpg"
else
  echo "warn   wallpaper missing: $ROOT/../wallpapers/1-grubox.jpg"
fi

marker="myDotFiles/debian/bash/bashrc"
if [[ -f "$HOME/.bashrc" ]] && grep -q "$marker" "$HOME/.bashrc"; then
  echo "bashrc already sources debian/bash/bashrc"
else
  echo
  echo "Add this to ~/.bashrc (not done automatically):"
  echo "  # $marker"
  echo "  source \"$ROOT/bash/bashrc\""
fi

echo
echo "Done. Log in to the Hyprland session, or from a tty run: Hyprland"
echo "Then check: hyprctl reload && hyprctl configerrors"
