# Badger build VM

The VM in use is `badger-rosetta`: ARM64 Ubuntu 24.04 on Apple's virtualization, with x86-64 programs
(Rattle, Bazel) running through Rosetta, AVX2 included. Everything lives in `~/.badger-vm` (private Lima,
its own `LIMA_HOME`), so other VMs, Docker and Homebrew packages are left alone.

```sh
./up-rosetta.sh                           # host: create or start the VM, rosettad off
. ./env.sh
limactl shell badger-rosetta bash /badger/badger/vm/provision-rosetta.sh   # once, then provision.sh and toolchain.sh
./check-g0.sh                             # host: exit gate
```

`rosettad` (Rosetta's translation cache) has to stay off: with it on, Rattle's Stage 2 compiler crashes at
startup. `rosetta-off.sh` keeps it off across restarts. The guest is ARM64, so G0 checks 2 and 3 fail as
written; check 3b tests x86-64-v3 the way programs see it.

The setup scripts record what was done by hand in the current VM. Creating a VM from zero with them, G0
check 10, hasn't been run.

## The earlier QEMU VM

An x86-64 Ubuntu guest under QEMU emulation (`badger-x86.yaml`, `up.sh`, `build-qemu.sh`). It was too slow for
the bootstrap and was deleted on 2026-12-27; `up.sh` would build it again.

Requirements: Apple Silicon Mac, `gh`, `git`, `python3`, Xcode command line tools, Homebrew `glib`
and `pixman` (read only), at least 60 GiB free disk.

```sh
./up.sh                                   # host: build tools, create and start the VM
. ./env.sh
limactl shell badger bash /badger/badger/vm/provision.sh
limactl shell badger bash /badger/badger/vm/check-cpu.sh
limactl shell badger sudo systemd-run --unit=badger-toolchain --uid=$(id -u) -E HOME=/home/$(whoami).guest /badger/badger/vm/toolchain.sh
BADGER_VM=badger ./check-g0.sh                             # host: exit gate
./destroy.sh                              # host: deletes only the "badger" VM
```

`watchdog.sh` stops the VM if the host's free disk gets near 40 GiB. Hashes and dates in
`versions.lock` are split with `-`. Emulated timings are not performance evidence.

## Status (2026-12-27)

On `badger-rosetta` the bootstrap finished with Stage 4 equal to Stage 5, in two parts: `bootstrap.sh` up to
Stage 2, then its own remaining lines from Stage 3. The self-tests pass, and `badger-math` had a first proved
function with a negative control that is rejected. Phase 1 replaced that function with the `Fx` type.
