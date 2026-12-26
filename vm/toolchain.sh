#!/bin/bash
# Guest: clone the pinned Rattle onto the VM disk, bootstrap it, run the two self-tests.
# Every line is timestamped into /opt/badger/logs; memory is sampled every 60 s.
set -euo pipefail
. /badger/badger/vm/guest-lib.sh
export PATH="$HOME/.cargo/bin:$PATH"
L=/opt/badger/logs; SRC=/opt/badger/rattle
exec > >(while IFS= read -r line; do printf '%(%H:%M:%S)T %s\n' -1 "$line"; done | scrub >> "$L/toolchain.log") 2>&1
( while sleep 60; do awk -v t="$(date +%T)" '/^(MemAvailable|SwapFree)/{printf "%s %s %dMiB ",t,$1,$2/1024} END{print ""}' /proc/meminfo; uptime | sed 's/.*average/load average/'; df -m / | awk 'NR==2{print "disk_free_MiB=" $4}'; done >> "$L/mem.log" ) &
trap 'kill %1 2>/dev/null || true' EXIT
step() { echo "STEP $1 start"; local t=$SECONDS; shift; "$@"; echo "STEP done in $((SECONDS-t)) s"; }
clone() {
  [ -d "$SRC/.git" ] || git clone -q "$(lock RATTLE_REPO)" "$SRC"
  git -C "$SRC" checkout -q "$(unsplit RATTLE_SHA)"
  [ "$(git -C "$SRC" rev-parse HEAD)" = "$(unsplit RATTLE_SHA)" ] && echo "pinned HEAD ok"
}
step clone clone
cd "$SRC/antt"; step target rustup target add x86_64-unknown-linux-musl
cd "$SRC/rattle"
step bootstrap ./bootstrap.sh
step sha256 bash -c 'sha256sum build/rattle | cut -c1-64 | fold -w6 | paste -sd- - > /opt/badger/logs/rattle.sha256'
step cat bash -c 'out=$(echo hello | bazel run //tests/programs/cat); echo "cat prints: $out"; [ "$out" = hello ]'
step stack_test bazel test //tests/runner/stack:stack_test
echo "TOOLCHAIN OK"
