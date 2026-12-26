#!/bin/bash
# Deletes ONLY the "badger" instance in Badger's own LIMA_HOME.
set -euo pipefail
. "$(dirname "$0")/env.sh"
[ "$LIMA_HOME" = "$BADGER_HOME/lima" ] || { echo "unexpected LIMA_HOME" >&2; exit 1; }
limactl delete -f badger
