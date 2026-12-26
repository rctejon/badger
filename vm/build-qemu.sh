#!/bin/bash
# Build a private QEMU (x86_64 TCG only) under ~/.badger-vm. No Homebrew changes.
set -euo pipefail
B="$HOME/.badger-vm"; PFX="$B/qemu"; SRC="$B/src"; mkdir -p "$SRC"; cd "$SRC"
QV=$(grep -E "^QEMU_VERSION=" "$(dirname "$0")/versions.lock" | cut -d= -f2)
export PATH="$PFX/bin:$B/buildenv/bin:$PATH"
export PKG_CONFIG_PATH="$PFX/lib/pkgconfig:/opt/homebrew/opt/glib/lib/pkgconfig:/opt/homebrew/lib/pkgconfig"
J=8
if [ ! -x "$PFX/bin/pkgconf" ]; then
  git clone -q --depth 1 --branch pkgconf-2.5.1 https://github.com/pkgconf/pkgconf.git
  meson setup pkgconf/_b pkgconf --prefix="$PFX" --libdir=lib -Dtests=disabled >/dev/null && ninja -C pkgconf/_b install >/dev/null
  ln -sf pkgconf "$PFX/bin/pkg-config"
fi
export PKG_CONFIG="$PFX/bin/pkg-config"
if [ ! -f "$PFX/lib/pkgconfig/slirp.pc" ]; then
  git clone -q --depth 1 --branch v4.9.1 https://gitlab.freedesktop.org/slirp/libslirp.git
  meson setup libslirp/_b libslirp --prefix="$PFX" --libdir=lib >/dev/null && ninja -C libslirp/_b install >/dev/null
fi
tar -xf "$B/dl/qemu-$QV.tar.xz" -C "$SRC"
cd qemu-$QV && mkdir -p build && cd build
../configure --prefix="$PFX" --target-list=x86_64-softmmu --enable-slirp --enable-virtfs --enable-tools \
  --disable-docs --disable-cocoa --disable-sdl --disable-gtk --disable-vnc --disable-curses --disable-werror
ninja -j$J && ninja install
"$PFX/bin/qemu-system-x86_64" --version
