#!/bin/bash
# Guest: keep Rosetta's translation cache (rosettad) off. It maps cached code over part of Rattle's compiler, which
# then crashes at startup. Lima enables the service at every boot, so a condition that never holds stops it from starting.
set -euo pipefail
sudo install -d /etc/systemd/system/rosettad.service.d
printf '[Unit]\nConditionPathExists=/etc/badger-allow-rosettad\n' | sudo tee /etc/systemd/system/rosettad.service.d/off.conf >/dev/null
sudo systemctl daemon-reload
sudo systemctl stop rosettad 2>/dev/null || true
[ "$(systemctl is-active rosettad)" != active ] && echo "rosettad is off"
