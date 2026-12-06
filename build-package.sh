#!/usr/bin/env bash
# Builds the patched plasma6-wallpapers-wallpaper-engine-git package.
# Requirements (Arch-based distros): base-devel cmake extra-cmake-modules vulkan-headers
# Usage: ./build-package.sh
set -euo pipefail
cd "$(dirname "$0")"

PKGVER=0.5.4.r108.g9e60b36
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

echo ">> Cloning upstream sources..."
git clone --depth 1 https://github.com/catsout/wallpaper-engine-kde-plugin.git \
    "$WORK/wallpaper-engine-kde-plugin"
git -C "$WORK/wallpaper-engine-kde-plugin" submodule update --init --depth 1 src/backend_scene
git -C "$WORK/wallpaper-engine-kde-plugin/src/backend_scene" submodule update --init --depth 1

echo ">> Applying patch..."
patch -d "$WORK/wallpaper-engine-kde-plugin/src/backend_scene" -p1 \
    < patches/0001-bone-order-and-mdls-alignment.patch

echo ">> Creating source tarball..."
tar -czf "wallpaper-engine-kde-plugin-${PKGVER}.tar.gz" -C "$WORK" wallpaper-engine-kde-plugin

echo ">> Building package..."
makepkg -f --nocheck

echo
echo ">> Done. Install with:"
ls -1 plasma6-wallpapers-wallpaper-engine-git-*.pkg.tar.zst | tail -1 | \
    xargs -I{} echo "   sudo pacman -U {}"
