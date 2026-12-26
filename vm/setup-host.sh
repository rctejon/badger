#!/bin/bash
# One-time host setup: private Lima 2.2.1 (+ x86-64 guest agent) and a private QEMU under ~/.badger-vm.
# Needs: gh, git, python3, Xcode command line tools, Homebrew glib (read-only; nothing is installed or upgraded).
set -euo pipefail
. "$(dirname "$0")/env.sh"
mkdir -p "$BADGER_HOME/dl" "$BADGER_HOME/lima-dist"
cd "$BADGER_HOME/dl"
LV=$(lock LIMA_VERSION)
if [ ! -x "$BADGER_HOME/lima-dist/bin/limactl" ]; then
  gh release download "v$LV" -R lima-vm/lima --clobber -p "lima-$LV-Darwin-arm64.tar.gz" \
    -p "lima-additional-guestagents-$LV-Darwin-arm64.tar.gz" -p SHA256SUMS
  shasum -a 256 --ignore-missing -c SHA256SUMS
  for f in lima-"$LV"-Darwin-arm64.tar.gz lima-additional-guestagents-"$LV"-Darwin-arm64.tar.gz; do
    tar -xzf "$f" -C "$BADGER_HOME/lima-dist"; done
fi
if [ ! -x "$BADGER_HOME/qemu/bin/qemu-system-x86_64" ]; then
  QV=$(lock QEMU_VERSION)
  [ -f "qemu-$QV.tar.xz" ] || curl -sSfLO "https://download.qemu.org/qemu-$QV.tar.xz"
  echo "$(unsplit QEMU_SHA256)  qemu-$QV.tar.xz" | shasum -a 256 -c -
  [ -x "$BADGER_HOME/buildenv/bin/meson" ] || { python3 -m venv "$BADGER_HOME/buildenv"; "$BADGER_HOME/buildenv/bin/pip" -q install meson ninja; }
  "$BADGER_VM_DIR/build-qemu.sh"
fi
