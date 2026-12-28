#!/bin/bash
# Host: Gate G1, checks 1 to 8, from a clean checkout of the commits in g1.lock. This run is check 9.
# Usage: g1/check-g1.sh [OUT_DIR]   Needs the badger-rosetta VM (vm/up-rosetta.sh) and a clean network path to GitHub.
# SOURCE=/path/to/repos clones from there instead of GitHub. Exit 0 only if all eight pass.
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd); . "$here/../vm/env.sh"
out=${1:-$HOME/.badger-vm/g1/$(date +%m%d-%H%M)}; mkdir -p "$out"; out=$(cd "$out" && pwd)
source=${SOURCE:-https://github.com/rctejon}
# The checkout has to lie under the folder that the VM mounts as /badger.
root=$(cd "$here/../.." && pwd); [ -d "$root/badger" ] || { echo "this repo has to be named badger"; exit 2; }
work=$(mktemp -d "${BADGER_MOUNT:-$HOME/code/badger}/.g1-XXXXXX") || exit 2; trap 'rm -rf "$work"' EXIT
guest=/badger/$(basename "$work")

scrub() { sed -E 's/[0-9]{8,}/<num>/g'; }
while IFS='= ' read -r repo pin; do
  case $repo in ''|\#*) continue ;; esac
  sha=$(tr -d - <<< "$pin")
  git clone -q "$source/$repo" "$work/$repo" && git -C "$work/$repo" checkout -q --detach "$sha" \
    && [ "$(git -C "$work/$repo" rev-parse HEAD)" = "$sha" ] && [ -z "$(git -C "$work/$repo" status --porcelain)" ] \
    || { echo "FAIL: $repo isn't a clean checkout of its pin"; exit 2; }
  echo "$repo at $pin"
done < "$here/g1.lock" | tee "$out/pins.txt"
[ "${PIPESTATUS[0]}" = 0 ] || exit 2
[ "$(limactl shell --workdir / "$BADGER_VM" git -C /opt/badger/rattle rev-parse HEAD)" = "$(unsplit RATTLE_SHA)" ] || { echo "FAIL: Rattle isn't at its pin"; exit 2; }

failed=0
# check NUMBER WHAT COMMAND.. : runs the command in the VM, in the checkout; its log goes to OUT_DIR.
check() {
  local n=$1 what=$2 start=$SECONDS verdict=PASS; shift 2
  limactl shell --workdir / "$BADGER_VM" bash -c "cd $guest && export BADGER_ROOT=$guest && $*" < /dev/null 2>&1 | scrub > "$out/$n.log"
  [ "${PIPESTATUS[0]}" = 0 ] || { verdict=FAIL; failed=$((failed + 1)); }
  echo "G1.$n $verdict $what ($((SECONDS - start)) s, $out/$n.log)" | tee -a "$out/results.txt"
}
: > "$out/results.txt"
check 1 "badger_math: every proof, no unsafe, unconfined or float" "badger-math/tools/check.sh"
check 2 "badger_math: 4 negative controls" "badger-math/tools/negative-control.sh"
check 3 "sine and cosine at all 65,536 angles, random numbers, square root" "WS=\$(mktemp -d) badger-math/tests/trig/run.sh && badger-math/tools/known-tests.sh"
check 4 "badger_softrender: index, divisor and overflow proofs" "badger-softrender/tools/check.sh"
check 5 "shared edges, and C+ against the simple rule" "badger-softrender/tools/tests.sh"
check 6 "badger_softrender: 4 negative controls" "badger-softrender/tools/negative-control.sh"
check 7 "cube at 3 ticks, 10 runs each, one hash per tick" "badger-playground/tools/check.sh --app && badger-playground/tools/build-app.sh $guest/cube && badger-playground/tools/runs.sh $guest/cube"
check 8 "cube against the golden hashes and the separate reference" "badger-playground/tools/golden.sh $guest/cube && badger-playground/tools/negative-control.sh"
echo "$((8 - failed)) of 8 pass" | tee -a "$out/results.txt"
[ $failed = 0 ]
