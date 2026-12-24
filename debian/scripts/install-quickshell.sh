#!/usr/bin/env bash
# Build Quickshell on Debian and install it to ~/.local.
# Omarchy ships its own Quickshell package. Debian does not, so this is the
# install step. Rebuild after every Qt 6 upgrade; Quickshell uses private Qt APIs.
set -euo pipefail

if [[ -d /usr/share/omarchy && "${1:-}" != "--force" ]]; then
  echo "This machine already has Omarchy's Quickshell. Not building another."
  echo "Run this on Debian, or pass --force."
  exit 1
fi

sudo apt install \
  build-essential cmake ninja-build pkg-config \
  qt6-base-dev qt6-base-private-dev \
  qt6-declarative-dev qt6-declarative-private-dev \
  qt6-wayland-dev qt6-shadertools-dev qt6-svg-dev \
  libdrm-dev libgbm-dev libvulkan-dev \
  libwayland-dev wayland-protocols \
  libpipewire-0.3-dev libpam0g-dev libpolkit-gobject-1-dev \
  libglib2.0-dev libjemalloc-dev libcli11-dev spirv-tools \
  libxcb1-dev extra-cmake-modules

src="${XDG_CACHE_HOME:-$HOME/.cache}/quickshell-src"
mkdir -p "$(dirname "$src")"
if [[ -d "$src/.git" ]]; then
  git -C "$src" pull --ff-only
else
  git clone --depth 1 https://github.com/quickshell-mirror/quickshell "$src"
fi

cmake -GNinja -B "$src/build" -S "$src" \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_INSTALL_PREFIX="$HOME/.local" \
  -DDISTRIBUTOR="myDotFiles debian" \
  -DCRASH_HANDLER=OFF
cmake --build "$src/build"
cmake --install "$src/build"

echo
echo "Installed: $HOME/.local/bin/qs"
echo "Make sure ~/.local/bin is on PATH, then: desk shell"
