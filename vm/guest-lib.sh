# Sourced in the guest.
lock() { grep -E "^$1=" /badger/badger/vm/versions.lock | cut -d= -f2-; }
unsplit() { lock "$1" | tr -d '-'; }
# Keep logs free of long digit runs.
scrub() { sed -uE 's/[0-9]{8,}/<num>/g'; }
