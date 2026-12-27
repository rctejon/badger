# Badger-only toolchain. Nothing here touches system Lima, ~/.lima, Docker or Homebrew packages.
export BADGER_HOME="${BADGER_HOME:-$HOME/.badger-vm}"
export LIMA_HOME="$BADGER_HOME/lima"
export PATH="$BADGER_HOME/lima-dist/bin:$BADGER_HOME/qemu/bin:$PATH"
BADGER_VM_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export BADGER_VM_DIR
BADGER_VM="${BADGER_VM:-badger-rosetta}"  # the VM that check-g0.sh and watchdog.sh act on
# Read a value from versions.lock. Hashes and dates are stored split with "-" (no long digit runs).
lock() { grep -E "^$1=" "$BADGER_VM_DIR/versions.lock" | cut -d= -f2-; }
unsplit() { lock "$1" | tr -d '-'; }
