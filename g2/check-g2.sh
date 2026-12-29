#!/bin/bash
# Host: Gate G2, checks 1 to 8, from a clean checkout of the commits in g2.lock. This run is check 12, with the broken copies.
# Checks 9 and 10 run on GitHub's x86-64 machine (bench branch of badger-playground), check 11 is live.sh.
# Usage: g2/check-g2.sh [OUT_DIR]   Needs the badger-rosetta VM (vm/up-rosetta.sh) and a way to GitHub.
# SOURCE=/path/to/repos clones from there instead of GitHub. Exit 0 only if all of them pass.
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd); . "$here/../vm/env.sh"
out=${1:-$HOME/.badger-vm/g2/$(date +%m%d-%H%M)}; mkdir -p "$out"; out=$(cd "$out" && pwd)
source=${SOURCE:-https://github.com/rctejon}
mount=${BADGER_MOUNT:-$HOME/code/badger}  # the VM sees this folder as /badger
work=$(mktemp -d "$mount/.g2-XXXXXX") || exit 2; trap 'rm -rf "$work"' EXIT
guest=/badger/$(basename "$work")

scrub() { sed -E 's/[0-9]{8,}/<num>/g'; }
while IFS='= ' read -r repo pin; do
  case $repo in ''|\#*) continue ;; esac
  sha=$(tr -d - <<< "$pin")
  git clone -q "$source/$repo" "$work/$repo" && git -C "$work/$repo" checkout -q --detach "$sha" \
    && [ "$(git -C "$work/$repo" rev-parse HEAD)" = "$sha" ] && [ -z "$(git -C "$work/$repo" status --porcelain)" ] \
    || { echo "FAIL: $repo isn't a clean checkout of its pin"; exit 2; }
  echo "$repo at $pin"
done < "$here/g2.lock" | tee "$out/pins.txt"
[ "${PIPESTATUS[0]}" = 0 ] || exit 2
[ "$(limactl shell --workdir / "$BADGER_VM" git -C /opt/badger/rattle rev-parse HEAD)" = "$(unsplit RATTLE_SHA)" ] || { echo "FAIL: Rattle isn't at its pin"; exit 2; }

: > "$out/results.txt"
# check NAME WHAT COMMAND.. : runs the command in the VM, in the checkout; its log goes to OUT_DIR/NAME.log.
check() {
  local n=$1 what=$2 start=$SECONDS verdict=PASS; shift 2
  limactl shell --workdir / "$BADGER_VM" bash -c "cd $guest && export BADGER_ROOT=$guest && $*" < /dev/null 2>&1 | scrub > "$out/$n.log"
  [ "${PIPESTATUS[0]}" = 0 ] || verdict=FAIL
  echo "G2.$n $verdict $what ($((SECONDS - start)) s)" | tee -a "$out/results.txt"
}
# Bazel runs one build at a time, and later ones find the results of the first three. The tests run side by side, so the times
# that they print here are no measurement: check 10 is on the x86-64 machine.
swarm='$HOME/g2-swarm'
check 1-2-3-ecs "badger_ecs: 0 open goals, no unsafe, float or clock; its proofs say that a living entity is in its row and that a dead id stays dead" "badger-ecs/tools/check.sh"
check 1-core "badger_core: 0 open goals, no unsafe, float or clock" "badger-core/tools/check.sh"
check 1-swarm "badger_swarm: the same; and the program is built" "badger-playground/tools/check-swarm.sh && badger-playground/tools/build-swarm.sh $swarm"
check 2-3-world "the World and its tables against simple models" "badger-ecs/tools/world-bench.sh && badger-ecs/tests/tables/run.sh" &
check 4-5-replay "1,000,000 random commands against the Python model; switching 100,000 tags moves no row" "badger-ecs/tools/replay-tests.sh" &
check 6-side "tags, rare data, links and pairs against plain lists" "badger-ecs/tools/side-tests.sh" &
check 7-runs "1,000 ticks, ten runs, one hash for each tick" "badger-playground/tools/runs-swarm.sh $swarm" &
check 8-histories "the swarm: three histories, one hash; shuffled systems; a flipped bit is found" "$swarm --histories" &
check 8-tree "whole states: the hash tree against the Python model, shuffled systems, flipped bits" "badger-core/tools/known-tests.sh && badger-core/tools/world-tests.sh" &
check 11-pictures "the swarm's pictures against the separate reference, and its messages" "badger-playground/tools/golden-swarm.sh $swarm && badger-playground/tools/test-listen.py $swarm swarm" &
wait
check 12-ecs "badger_ecs: every broken copy is caught" "badger-ecs/tools/negative-control.sh"
check 12-core "badger_core: every broken copy is caught" "badger-core/tools/negative-control.sh"
check 12-swarm "badger_swarm: every broken copy is caught" "badger-playground/tools/negative-control-swarm.sh"
caught=$(cat "$out"/12-*.log | grep -cE '^CONTROL [0-9]+ PASS'); missed=$(cat "$out"/12-*.log | grep -cE '^CONTROL [0-9]+ FAIL')
echo "broken copies caught: $caught, missed: $missed (the gate asks for 8 of 8)" | tee -a "$out/results.txt"
failed=$(grep -c ' FAIL ' "$out/results.txt"); echo "$(grep -c ' PASS ' "$out/results.txt") parts pass, $failed fail" | tee -a "$out/results.txt"
[ "$failed" = 0 ] && [ "$missed" = 0 ] && [ "$caught" -ge 8 ]
