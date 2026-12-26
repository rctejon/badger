#!/bin/bash
# Guest: packages, rustup, Bazelisk. Safe to re-run.
set -euo pipefail
. /badger/badger/vm/guest-lib.sh
export DEBIAN_FRONTEND=noninteractive
sudo apt-get update -q
sudo apt-get install -y -q build-essential git curl ca-certificates pkg-config musl-tools unzip zip python3
# Bazel's sandbox needs unprivileged user namespaces (restricted by default on 24.04). Only this VM.
echo 'kernel.apparmor_restrict_unprivileged_userns=0' | sudo tee /etc/sysctl.d/60-badger-userns.conf >/dev/null
sudo sysctl -q --system >/dev/null
command -v "$HOME/.cargo/bin/rustup" >/dev/null || curl -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal --default-toolchain none
v=$(lock BAZELISK_VERSION)
curl -sSfL -o /tmp/bazelisk "https://github.com/bazelbuild/bazelisk/releases/download/$v/bazelisk-linux-amd64"
echo "$(unsplit BAZELISK_SHA256)  /tmp/bazelisk" | sha256sum -c -
sudo install -m 755 /tmp/bazelisk /usr/local/bin/bazel
sudo install -d -o "$(id -u)" -g "$(id -g)" /opt/badger /opt/badger/logs
gcc --version | sed -n 1p; git --version; ldd --version | sed -n 1p
