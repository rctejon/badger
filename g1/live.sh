#!/bin/bash
# Host: Gate G1, checks 10 and 12: the real cube in the VM, the real SDL3 window on this machine, TCP between them.
# Usage: g1/live.sh [OUT_DIR]   Needs the VM, `cube` built by badger-playground/tools/build-app.sh to ~/cube in the VM,
# and badger-window built by badger-window/host/build.sh. A window opens for about 25 seconds.
# The keys are SDL events made by the program (--synthetic-key), not a hand on the keyboard.
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd); . "$here/../vm/env.sh"
out=${1:-$HOME/.badger-vm/g1/live-$(date +%m%d-%H%M)}; mkdir -p "$out"; out=$(cd "$out" && pwd)
window=${WINDOW:-$BADGER_HOME/build/host/badger-window}; port=${PORT:-7461}; cube=${CUBE:-'$HOME/cube'}
reference=${REFERENCE:-$here/../../badger-playground/reference/cube.py}
code=$(mktemp); trap 'kill $game 2>/dev/null; limactl shell --workdir / "$BADGER_VM" pkill -f "cube --listen $port" 2>/dev/null; rm -f "$code"' EXIT
python3 -c 'import secrets; print(secrets.token_hex(16))' > "$code"
limactl shell --workdir / "$BADGER_VM" bash -c "exec $cube --listen $port" < "$code" > "$out/game.log" 2>&1 & game=$!
sleep 1
"$window" --port "$port" --code-file "$code" --log "$out/window-1.log" --frames 600 --check-readback --synthetic-key 4@200 \
  --snapshot "$out/frame-37.bmp@37" --exit-after 60 > "$out/window-1.out" 2>&1; echo "window 1 exit $?"
kill -0 $game || echo "the game ended early"
"$window" --port "$port" --code-file "$code" --log "$out/window-2.log" --frames 60 --check-readback --exit-after 30 > "$out/window-2.out" 2>&1; echo "window 2 exit $?"
kill -0 $game 2>/dev/null && alive=1 || alive=0
python3 -I "$reference" --ppm 37 > "$out/reference-37.ppm"
ALIVE=$alive python3 -I "$here/judge-live.py" "$out"
