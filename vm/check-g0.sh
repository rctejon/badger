#!/bin/bash
# Host: evaluate gate G0 against the running $BADGER_VM VM. Check 10 (rebuild from zero) is
# creating the VM again with every setup script, then this script again.
. "$(dirname "$0")/env.sh"
BADGER_REPOS="$HOME/code/badger"
g() { limactl shell --workdir /badger "$BADGER_VM" bash -c "$1"; }
r() { local n=$1 name=$2; shift 2; if "$@" >/dev/null 2>&1; then echo "G0.$n PASS $name"; else echo "G0.$n FAIL $name"; rc=1; fi; }
rc=0
disk() { [ "$(df -g / | awk 'NR==2{print $4}')" -ge 40 ]; }
arch() { [ "$(g 'uname -m')" = x86_64 ]; }
cpu()  { g 'bash /badger/badger/vm/check-cpu.sh'; }
mnt()  { local h="$BADGER_REPOS/.g0-host" v="$BADGER_REPOS/.g0-guest" ok=1
  echo from-host > "$h"; g 'grep -qx from-host /badger/.g0-host && echo from-guest > /badger/.g0-guest' && grep -qx from-guest "$v" && ok=0
  rm -f "$h" "$v"; return $ok; }
pin()  { [ "$(g 'git -C /opt/badger/rattle rev-parse HEAD')" = "$(unsplit RATTLE_SHA)" ]; }
boot() { g 'cd /opt/badger/rattle/rattle && cmp -s build/stage4/rattle build/stage5/rattle && test -s /opt/badger/logs/rattle.sha256'; }
cpu2() { g 'bash /badger/badger/vm/check-cpu-rosetta.sh'; }
self() { g 'cd /opt/badger/logs && cat toolchain.log selftest.log 2>/dev/null | grep -qE "cat.* prints: hello" && cat toolchain.log selftest.log 2>/dev/null | grep -qE "TOOLCHAIN OK|stack_test rc=0"'; }
proof(){ g 'bash /badger/badger-math/tools/check.sh'; }
neg()  { g 'bash /badger/badger-math/tools/negative-control.sh'; }
public(){ local d; for d in badger badger-math; do [ -f "$BADGER_REPOS/$d/LICENSE" ] || return 1
  ! git -C "$BADGER_REPOS/$d" grep -qIE 'BEGIN [A-Z ]*PRIVATE KEY|gh[pousr]_[A-Za-z0-9]{20}|AKIA[A-Z0-9]{16}' $(git -C "$BADGER_REPOS/$d" rev-list --all) || return 1; done; }
r 1 "host free disk >= 40 GiB" disk
r 2 "guest is x86_64" arch
r 3 "CPU flags, x86-64-v3, AVX2 program" cpu
[ "$BADGER_VM" != badger-rosetta ] || r 3b "x86-64-v3 as programs see it (Rosetta)" cpu2
r 4 "mount both directions" mnt
r 5 "rattle pin" pin
r 6 "bootstrap stage 4 = stage 5" boot
r 7 "self-test" self
r 8 "badger-math proof" proof
r 9 "negative control" neg
r 11 "LICENSE and no secrets" public
echo "G0.10 (rebuild from zero) is manual, see header"
exit $rc
