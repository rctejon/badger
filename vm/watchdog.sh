#!/bin/bash
# Host: stop the $BADGER_VM VM (only) if free space on / gets close to the 40 GiB floor.
. "$(dirname "$0")/env.sh"
while sleep 30; do
  free=$(df -g / | awk 'NR==2{print $4}')
  if [ "$free" -lt "${BADGER_MIN_FREE_GIB:-42}" ]; then
    echo "$(date +%T) free=${free}GiB below limit: stopping $BADGER_VM"; limactl stop -f "$BADGER_VM"
  fi
done
