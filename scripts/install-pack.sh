#!/bin/bash
# Install a SansOS on-demand pack on an installed system.
# The base ISO stays small (0.9-1.2 GB target) by NOT bundling these.
# Install only the packs you need, when you need them.
#
#   sudo ./scripts/install-pack.sh windows   — Steam + Proton + Bottles + gamemode
#   sudo ./scripts/install-pack.sh android   — Waydroid + Android image (~1 GB)
#   sudo ./scripts/install-pack.sh mac       — Darling, built from source (~5 GB, slow)
#
# Honest notes:
#  - windows pack: anti-cheat games still will NOT work. Wine limit.
#  - android pack: Waydroid needs SSE4.2 and a kernel with binder
#    support. That is Android's requirement, not ours.
#  - mac pack: Darling is a preview. Most Mac GUI apps do NOT work.
#    The build needs ~5 GB disk and 4 GB RAM and takes a long time.
set -euo pipefail

PACK="${1:-}"
if [ -z "$PACK" ]; then
    echo "Usage: sudo $0 windows|android|mac"
    echo "  windows — Steam + Proton + Bottles + gamemode"
    echo "  android — Waydroid (Android apps)"
    echo "  mac     — Darling (Mac apps, preview)"
    exit 2
fi

if [ "$(id -u)" -ne 0 ]; then
    echo "Run this as root: sudo $0 $PACK"
    exit 1
fi

case "$PACK" in
  windows)
    echo "=== Windows Engine pack ==="
    echo "Steam + Proton + Bottles + gamemode. Anti-cheat games still will not work."
    apt-get update
    apt-get install -y steam-installer gamemode mangohud
    flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || true
    flatpak install -y flathub com.usebottles.bottles || echo "Bottles Flatpak install failed — try again from the menu."
    echo "Done. Proton comes with Steam. Open Steam once to finish setup."
    ;;
  android)
    echo "=== Android / Waydroid pack ==="
    echo "Needs SSE4.2 and binder kernel support. Download is about 1 GB."
    apt-get update
    apt-get install -y waydroid lxc python3-gbinder || {
        echo "ERROR: 'waydroid' was not found in Debian's packages."
        echo "Install Waydroid from its own repo instead — see README, Wave 2 notes."
        exit 1
    }
    waydroid init || echo "waydroid init needs network — run 'sudo waydroid init' again when online."
    systemctl enable waydroid-container.service || true
    echo "Done. Start Waydroid once, then .apk files will install from Sans Launcher."
    ;;
  mac)
    echo "=== Mac / Darling pack ==="
    echo "This builds Darling from source: ~5 GB disk, 4 GB RAM, long build."
    echo "Mac GUI support is still experimental after install."
    exec "$(dirname "$0")/install-darling.sh"
    ;;
  *)
    echo "Unknown pack: $PACK"
    echo "Use: windows, android, or mac"
    exit 2
    ;;
esac
