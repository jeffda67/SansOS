"""Small tests for Sans Launcher routing.

Run:  python3 -m pytest test_launcher.py
  or: python3 test_launcher.py  (runs the checks by hand, no pytest needed)
The routing function is pure — it does not run any app — so these
tests are safe to run anywhere.
"""
import sys
from importlib.machinery import SourceFileLoader
from pathlib import Path

HERE = Path(__file__).resolve().parent
LAUNCHER = HERE / "sans-launcher"

# The launcher has no .py ending, so spec_from_file_location
# cannot guess a loader — load it explicitly by path.
mod = SourceFileLoader("sans_launcher", str(LAUNCHER)).load_module()


def test_exe_goes_to_wine():
    handler, cmd, _ = mod.route_for("game.exe")
    assert handler == "wine-exe"
    assert cmd[0] == "wine"


def test_msi_goes_to_wine_msiexec():
    handler, cmd, _ = mod.route_for("setup.msi")
    assert handler == "wine-msi"
    assert cmd == ["wine", "msiexec", "/i", "setup.msi"]


def test_apk_goes_to_waydroid():
    handler, cmd, _ = mod.route_for("app.apk")
    assert handler == "waydroid-apk"
    assert cmd[0] == "waydroid"


def test_deb_goes_to_installer():
    handler, cmd, _ = mod.route_for("app.deb")
    assert handler == "native-deb"


def test_dmg_goes_to_darling_preview():
    handler, cmd, _ = mod.route_for("app.dmg")
    assert handler == "darling-dmg"
    assert cmd[0] == "darling"


def test_rpm_is_unsupported():
    handler, cmd, _ = mod.route_for("app.rpm")
    assert handler == "unsupported-rpm"
    assert cmd is None


def test_unknown_file_falls_back_to_xdg_open():
    handler, cmd, _ = mod.route_for("notes.txt")
    assert handler == "xdg-open"


def test_check_returns_all_runtimes():
    runtimes = mod.check_runtimes()
    assert "wine (Windows .exe/.msi)" in runtimes
    assert "darling (Mac .dmg/.app, preview)" in runtimes
    assert all(isinstance(v, bool) for v in runtimes.values())


if __name__ == "__main__":
    tests = [v for k, v in sorted(globals().items()) if k.startswith("test_")]
    failed = 0
    for test in tests:
        try:
            test()
            print(f"PASS {test.__name__}")
        except AssertionError as exc:
            failed += 1
            print(f"FAIL {test.__name__}: {exc}")
    print(f"{len(tests) - failed}/{len(tests)} tests passed")
    sys.exit(1 if failed else 0)
