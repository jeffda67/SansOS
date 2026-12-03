#!/bin/bash
# Install Darling (Mac translation layer) on an installed SansOS / Debian system.
# OPTIONAL. NOT run by the ISO build. NOT run by default.
#
# WARNINGS — read before you run this:
#  - Darling is NOT in Debian. This builds it from source.
#  - The build needs about 5 GB of free disk and 4 GB of RAM.
#  - It takes a long time (often 30-60+ minutes).
#  - After it is installed, Mac GUI support is STILL experimental.
#    Command-line Mac tools, Homebrew and Python work well.
#    Most Mac GUI apps do NOT work. Final Cut Pro and the full
#    Xcode app do not work. Do not install this expecting them to.
#
# Usage:  sudo ./scripts/install-darling.sh
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
    echo "Run this as root: sudo ./scripts/install-darling.sh"
    exit 1
fi

echo "=== Darling install ==="
echo "This needs ~5 GB disk, 4 GB RAM, and a long time."
echo "Mac GUI apps are still experimental after install."
read -r -p "Continue? Type YES to go on: " answer
if [ "$answer" != "YES" ]; then
    echo "Stopped. Nothing was changed."
    exit 0
fi

echo "Step 1: install build tools"
apt-get update
apt-get install -y git cmake clang libsystemd-dev libcap-dev \
    libfuse-dev libudev-dev pkg-config

echo "Step 2: download Darling source"
rm -rf /tmp/darling
git clone --recursive https://github.com/darlinghq/darling.git /tmp/darling
cd /tmp/darling

echo "Step 3: build (this is the long step)"
mkdir -p build
cd build
cmake ..
make -j"$(nproc)"

echo "Step 4: install"
make install
ldconfig || true

echo "=== Done ==="
echo "Try it with:  darling shell"
echo "Inside the shell, try a command-line Mac tool first."
echo "Do not expect Mac GUI apps to work — most do not."
