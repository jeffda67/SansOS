#!/bin/bash
# Build the SansOS ISO on a real Linux PC.
# DO NOT RUN THIS ON THE SMALL VM — it has no KVM and ~0.7 GB RAM free.
# Needs: Debian 13 or Ubuntu 24.04, 8 GB RAM free, 20 GB free disk,
#        live-build installed (sudo apt install live-build).
# Run from this folder:  cd build && sudo ./build-iso.sh
set -euo pipefail
cd "$(dirname "$0")"

echo "=== SansOS build ==="
echo "Step 1: copy Sans Launcher into the ISO files"
mkdir -p config/includes.chroot/usr/local/bin
mkdir -p config/includes.chroot/usr/share/applications
cp ../launcher/sans-launcher config/includes.chroot/usr/local/bin/sans-launcher
cp ../launcher/sans-launcher.desktop config/includes.chroot/usr/share/applications/sans-launcher.desktop
chmod +x config/includes.chroot/usr/local/bin/sans-launcher
echo "Launcher copied."

echo "Step 2: check tools"
command -v lb >/dev/null 2>&1 || {
    echo "ERROR: live-build is not installed."
    echo "Run: sudo apt install live-build"
    exit 1
}
free -h | head -2
df -h . | tail -1

echo "Step 3: clean any old build"
lb clean || true

echo "Step 4: configure live-build"
# auto/config holds the lb config options.
chmod +x auto/config
lb config

echo "Step 5: build the ISO (this takes a long time)"
lb build

echo "=== Done ==="
ls -lh ./*.iso 2>/dev/null || ls -lh ./*.hybrid.iso 2>/dev/null || echo "No .iso file found — check the log above."
echo "Test it in a VM with KVM, or make a boot USB and try it on a spare PC."
