# Badger build VM

An isolated x86-64 Ubuntu 24.04 VM (QEMU TCG, AVX2) for the Rattle toolchain.
Everything lives in `~/.badger-vm` (private Lima, private QEMU, its own `LIMA_HOME`), so other
VMs, Docker and Homebrew packages are left alone.

Requirements: Apple Silicon Mac, `gh`, `git`, `python3`, Xcode command line tools, Homebrew `glib`
and `pixman` (read only), at least 60 GiB free disk.

```sh
./up.sh                                   # host: build tools, create and start the VM
. ./env.sh
limactl shell badger bash /badger/badger/vm/provision.sh
limactl shell badger bash /badger/badger/vm/check-cpu.sh
limactl shell badger sudo systemd-run --unit=badger-toolchain --uid=$(id -u) -E HOME=/home/$(whoami).guest /badger/badger/vm/toolchain.sh
./check-g0.sh                             # host: exit gate
./destroy.sh                              # host: deletes only the "badger" VM
```

`watchdog.sh` stops the VM if the host's free disk gets near 40 GiB. Hashes and dates in
`versions.lock` are split with `-`. Emulated timings are not performance evidence.

## Status (2026-12-26)

The CPU gate and the mount check pass. The Rattle bootstrap was stopped under emulation: stage 0
(building AnTT) was still compiling after 116 minutes. Upstream quotes about 15 minutes for that build
and 4 to 6 hours for the whole bootstrap on 12 native cores.
