#!/bin/bash
# Host: start the "badger-rosetta" VM (create it the first time) and make sure rosettad is off in it.
# Creating needs dl/ubuntu-noble-arm64.img in BADGER_HOME and the private Lima that setup-host.sh installs.
set -euo pipefail
. "$(dirname "$0")/env.sh"
if limactl list -q 2>/dev/null | grep -qx badger-rosetta; then
  limactl start --tty=false badger-rosetta
else
  sed -e "s|__BADGER_HOME__|$BADGER_HOME|g" -e "s|__HOME__|$HOME|g" "$BADGER_VM_DIR/badger-rosetta.yaml" > "$BADGER_HOME/badger-rosetta.yaml"
  limactl start --name=badger-rosetta --tty=false "$BADGER_HOME/badger-rosetta.yaml"
fi
limactl shell --workdir / badger-rosetta bash /badger/badger/vm/rosetta-off.sh
