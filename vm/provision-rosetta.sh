#!/bin/bash
# Guest (badger-rosetta): what an ARM64 guest needs on top of provision.sh. Run it before provision.sh, whose
# Bazelisk is an x86-64 program.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
sudo dpkg --add-architecture amd64
sudo tee /etc/apt/sources.list.d/amd64.sources >/dev/null <<'S'
Types: deb
URIs: http://archive.ubuntu.com/ubuntu
Suites: noble noble-updates noble-security
Components: main universe
Architectures: amd64
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg
S
# The ports mirror has no amd64 index.
grep -q '^Architectures:' /etc/apt/sources.list.d/ubuntu.sources || sudo sed -i 's/^Types: deb$/&\nArchitectures: arm64/' /etc/apt/sources.list.d/ubuntu.sources
sudo apt-get update -q
# zlib1g:amd64 is for the Java inside Bazel.
sudo apt-get install -y -q gcc-x86-64-linux-gnu g++-x86-64-linux-gnu libc6:amd64 libstdc++6:amd64 musl:amd64 musl-dev:amd64 zlib1g:amd64
bash /badger/badger/vm/rosetta-off.sh
