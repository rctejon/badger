#!/bin/bash
# Host: create (first time) and start the "badger" VM.
set -euo pipefail
. "$(dirname "$0")/env.sh"
"$BADGER_VM_DIR/setup-host.sh"
cd "$BADGER_HOME/dl"
if [ ! -f ubuntu-noble-amd64.img ]; then
  curl -sSfL -o img.part "https://cloud-images.ubuntu.com/releases/noble/release-$(unsplit UBUNTU_RELEASE)/ubuntu-24.04-server-cloudimg-amd64.img"
  echo "$(unsplit UBUNTU_SHA256)  img.part" | shasum -a 256 -c -
  mv img.part ubuntu-noble-amd64.img
fi
if limactl list -q 2>/dev/null | grep -qx badger; then
  limactl start badger
else
  sed -e "s|__BADGER_HOME__|$BADGER_HOME|g" -e "s|__HOME__|$HOME|g" "$BADGER_VM_DIR/badger-x86.yaml" > "$BADGER_HOME/badger.yaml"
  limactl start --name=badger --tty=false --timeout=30m "$BADGER_HOME/badger.yaml"
fi
