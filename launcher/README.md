# Sans Launcher

One small Python app. Double-click a file and it picks the right tool.

- `.exe` / `.msi` → Wine
- `.apk` → Waydroid
- `.deb` → system installer
- `.AppImage` → run it
- `.flatpak` / `.flatpakref` → Flatpak
- `.dmg` / `.app` → Darling shell (preview — most Mac GUI apps do not work)
- anything else → normal Linux app for that file

If the tool is missing, it says so in plain language. It never
pretends the app opened.

## Try it

```bash
./sans-launcher --check
./sans-launcher --packs
./sans-launcher --dry-run my-game.exe
./sans-launcher my-game.exe
```

On-demand packs keep the base ISO small: Windows Engine, Android /
Waydroid and Mac / Darling are fetched only when you turn them on.
If a file needs a pack that is not installed, the launcher names
the pack and the command to install it.

Log: `~/.local/share/sans-launcher/launcher.log`

## Tests

```bash
python3 test_launcher.py
```
