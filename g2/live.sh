#!/bin/bash
# Host: Gate G2, check 11: 100,000 moving dots from the VM in the SDL3 window on this machine, 600 frames in order.
# Usage: g2/live.sh [OUT_DIR]   Needs the VM, ~/g2-swarm in it (check-g2.sh puts it there), and badger-window built by
# badger-window/host/build.sh. A window opens for about 15 seconds. Somebody still has to look at it.
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd); . "$here/../vm/env.sh"
out=${1:-$HOME/.badger-vm/g2/live-$(date +%m%d-%H%M)}; mkdir -p "$out"; out=$(cd "$out" && pwd)
window=${WINDOW:-$BADGER_HOME/build/host/badger-window}; port=${PORT:-7462}; swarm=${SWARM:-'$HOME/g2-swarm'}
reference=${REFERENCE:-$here/../../badger-playground/reference/swarm.py}
code=$(mktemp); trap 'kill $game 2>/dev/null; rm -f "$code"' EXIT
python3 -c 'import secrets; print(secrets.token_hex(16))' > "$code"
python3 -B "$reference" --ppm 300 > "$out/reference-300.ppm" & drawing=$!
limactl shell --workdir / "$BADGER_VM" bash -c "exec $swarm --listen $port --ticks 600" < "$code" > "$out/game.log" 2>&1 & game=$!
sleep 1
"$window" --port "$port" --code-file "$code" --log "$out/window.log" --frames 600 --check-readback \
  --snapshot "$out/frame-300.bmp@300" --exit-after 60 > "$out/window.out" 2>&1; echo "window exit $?"
wait $drawing || echo "the reference failed"
python3 -I "$here/judge-live.py" "$out"
