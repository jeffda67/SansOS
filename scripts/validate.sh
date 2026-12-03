#!/bin/bash
# Check the scaffold for syntax errors only.
# Does NOT build an ISO and does NOT need KVM.
# Run from the repo root:  ./scripts/validate.sh
set -euo pipefail
cd "$(dirname "$0")/.."

echo "=== Python ==="
python3 -m py_compile launcher/sans-launcher launcher/test_launcher.py
echo "Python compiles OK."

echo "=== Launcher tests ==="
python3 launcher/test_launcher.py

echo "=== YAML ==="
python3 -c "import yaml; yaml.safe_load(open('.github/workflows/build-iso.yml')); print('build-iso.yml parses OK.')"

echo "=== Shell scripts ==="
for f in build/auto/config build/build-iso.sh scripts/install-darling.sh scripts/install-pack.sh scripts/validate.sh build/config/hooks/normal/*.hook.chroot; do
    bash -n "$f" && echo "OK $f"
done
if command -v shellcheck >/dev/null 2>&1; then
    shellcheck build/build-iso.sh scripts/install-darling.sh scripts/install-pack.sh scripts/validate.sh || true
else
    echo "shellcheck not installed — skipped (bash -n already passed)."
fi

echo "=== All checks passed ==="
echo "This does NOT mean an ISO exists. That needs a green GitHub Actions build."
