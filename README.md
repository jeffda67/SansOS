# SansOS — one desktop for Linux, Windows, Mac and Android apps

> Full version, lightweight build. Not the small toy version, not a heavy KDE build.
> This is Wave 1: the scaffold. **There is no ISO yet.**
> An ISO only counts when a GitHub Actions build goes green and
> the file is uploaded as an artifact. Do not tell anyone it is
> finished before that.

## Priorities, in order (sans, 2026-12-03)

1. **Better performance — very needed**
2. **More compatibility**
3. **Smaller ISO and lower requirements** — CPU, GPU, RAM, disk, everything

That is why there is no KDE Plasma here. KDE is heavy. This build
uses **labwc**, a light Wayland compositor, with no blur and no
heavy effects. Old GPUs work with a software-render fallback
(Mesa / llvmpipe). It is built to run on the PCs Windows 11 left behind.

## What this is

A Linux desktop that tries to run apps from four places on one screen:

| Apps from | How it runs them | What works |
| --- | --- | --- |
| Linux (.deb, .AppImage, Flatpak) | Native | Works. This is the base system. |
| Windows (.exe, .msi) | Wine core in the base ISO, full Windows Engine as an on-demand pack | Lots of apps and Steam games work. See limits below. |
| Android (.apk) | Waydroid — a full Android system in a container, on-demand pack | Most APKs work. Play Store needs extra setup (GAPPS). |
| Mac (.dmg, .app) | Darling — a Mac translation layer, like Wine for macOS, on-demand pack | **Experimental / preview only.** See limits below. |

Base: **Debian 13 (Trixie) minimal, labwc desktop.**
Why Debian and not Arch like FlowOS: Debian live-build is stable,
well documented, and the ISO build is repeatable in GitHub Actions.
Why labwc and not KDE: low RAM, low GPU, fast boot, works with
software rendering when the GPU is old or missing.

Name is a working title. Call it SansOS for now. Rename later if you want.

## How the small ISO works — on-demand packs

The base ISO does **NOT** bundle everything. That is the whole trick,
and the same trick FlowOS uses.

Base ISO has: Linux + labwc desktop + Sans Launcher + Wine core.

Everything else is an **on-demand pack** — the launcher fetches it
only when you turn it on:

| Pack | What you get | Rough size (estimate) |
| --- | --- | --- |
| `windows` | Steam + Proton + Bottles + gamemode + extra Wine tools | ~1-2 GB download |
| `android` | Waydroid + Android image | ~1 GB download |
| `mac` | Darling (built from source) | ~5 GB to build, see Darling notes |

Install a pack on an installed system with:

```bash
sudo ./scripts/install-pack.sh windows
sudo ./scripts/install-pack.sh android
sudo ./scripts/install-pack.sh mac
```

Or check what is installed with:

```bash
./launcher/sans-launcher --packs
```

If you double-click a `.exe` and Wine is not there yet, the launcher
says so in plain language and tells you which pack to install.
It never pretends an app opened when it did not.

## Honest limits — read this first

- **Mac GUI apps mostly do NOT work in 2026.** Darling runs
  command-line Mac tools, Homebrew and Python well. Most Mac GUI
  apps do not run. Final Cut Pro and the full Xcode app do not run.
  Darling is in this project as a preview, not a promise.
- **Anti-cheat games do not work.** Games that need kernel
  anti-cheat (many online shooters) will not run under Wine/Proton.
  This is a Wine limit, not a bug in this project.
- **Windows apps need a Windows licence for some things.**
  Wine runs many .exe files for free. Microsoft Office and Photoshop
  are not guaranteed — they may install, may be slow, or may not run.
  Test one app at a time.
- **No speed claims.** We do not claim it is faster than Windows 11.
  Nobody has measured that yet.
- **Waydroid needs a normal PC kernel with binder support.**
  It does not work inside every virtual machine. Test on real hardware
  or a VM with KVM if you can.

## CPU requirements — honest split

- **Base desktop:** any x86-64 CPU. No TPM 2.0, no Secure Boot,
  no SSE4.2 / POPCNT required for the base desktop.
- **Android apps via Waydroid:** still need SSE4.2. That is
  Waydroid / Android's requirement, not ours.
- **Adobe-type Windows apps:** still need SSE4.2 / AVX2. That is
  those apps' requirement, not ours.
- If your CPU is very old, Linux apps and light Windows apps
  still work. Heavy Android / Adobe apps may not.

## Size and hardware — targets, not promises

All numbers below are **targets**. Nothing is measured yet — there
is no ISO to measure.

- ISO target: **0.9-1.2 GB** (estimate)
- Boot the light desktop: **256 MB RAM**
- Full desktop: **512 MB-1 GB RAM**
- Recommended for real use, especially Windows apps: **4-8 GB RAM**
- Installed size target: **8-12 GB base install** — under
  FlowOS's 20 GB minimum
- Disk: **8 GB free minimum, 20 GB recommended**
- CPU: any 64-bit Intel or AMD, x86_64
- GPU: any — old GPUs use Mesa / llvmpipe software rendering.
  No blur or heavy effects in the desktop, on purpose.
- No TPM 2.0 or Secure Boot needed. Secure Boot must be off to boot the ISO.

## Performance — what is actually in the build

- **labwc** instead of KDE Plasma: far less RAM and GPU use.
- **zram** enabled: compressed RAM swap, helps low-RAM PCs a lot.
- **zstd squashfs compression** for the ISO: faster to decompress
  than xz, so the live system feels quicker to boot and load.
- **No blur, no animations-heavy effects** in the desktop.
- **Firmware + Mesa drivers** included, so old Intel / AMD / Nvidia
  GPUs are detected instead of falling back to a black screen.
- Packs are on-demand, so a PC that only needs Linux + Wine
  never downloads or stores the Android and Mac runtimes.

## How to use it (once the ISO exists)

1. Download the ISO from the GitHub Actions run (Artifacts section).
2. Make a boot USB with Rufus (Windows) or Balena Etcher, or `dd` on Linux.
3. Boot the PC from the USB. Pick **SansOS Live**.
4. Try apps from the desktop. Double-click a file to open it:
   - `.exe` / `.msi` opens in Wine
   - `.apk` installs into Waydroid (install the `android` pack first)
   - `.deb` installs with the system installer
   - `.dmg` / `.app` opens in Darling (preview — expect failures, install the `mac` pack first)
5. Or open **Sans Launcher** from the menu and pick a file there.

## How to build it

Do NOT build on the small VM. It has no KVM and very little free RAM.
Build in GitHub Actions instead.

### Option A — GitHub Actions (the normal way)

1. Push this folder to a GitHub repo.
2. Go to Actions > **Build SansOS ISO**.
3. Press **Run workflow**.
4. Wait for the run to go green.
5. Download the ISO from Artifacts at the bottom of the run page.

That is it. The workflow file is `.github/workflows/build-iso.yml`.

### Option B — build on your own PC (Linux, advanced)

You need Debian 13 or Ubuntu 24.04, at least 8 GB RAM free,
about 20 GB free disk, and `live-build` installed.

```bash
cd build
sudo ./build-iso.sh
# ISO appears in build/ as sansos-*.iso
```

Do not run this on a machine with no free disk. It downloads
several gigabytes of packages.

## What is in this folder

```
README.md                  — this file
.github/workflows/         — GitHub Actions ISO build
  build-iso.yml
build/                     — Debian live-build config
  auto/config              — live-build settings (Debian 13, labwc, zstd)
  config/package-lists/    — which packages go in the ISO
  config/hooks/normal/     — setup steps run while the ISO is built
  config/includes.chroot/  — files copied into the ISO (filled in by build-iso.sh)
  config/preseed/          — installer answers
  build-iso.sh             — local build script (do not run on the small VM)
launcher/                  — Sans Launcher, the app that routes files
  sans-launcher            — Python app, no extra libraries needed
  sans-launcher.desktop    — menu entry
  test_launcher.py         — small tests for file routing
scripts/
  install-pack.sh          — install windows / android / mac pack on demand
  install-darling.sh       — optional Darling install (same as the mac pack)
  validate.sh              — checks Python, YAML and shell files for syntax errors
```

## The launcher

Sans Launcher looks at the file ending and picks the right tool:

- `.deb` → system installer
- `.AppImage` → make it runnable, then run it
- `.flatpak` / `.flatpakref` → Flatpak
- `.exe` → Wine
- `.msi` → Wine (`msiexec /i`)
- `.apk` → Waydroid (`waydroid app install`)
- `.dmg` → Darling — tries to open it in a Darling shell
- `.app` (Mac bundle) → Darling shell
- anything else → opens with the normal Linux app for that file

If the tool it needs is not installed, it says so in plain language,
names the pack that provides it, and writes what happened to
`~/.local/share/sans-launcher/launcher.log`.
It never pretends an app opened when it did not.

Check what is installed:

```bash
./launcher/sans-launcher --check
./launcher/sans-launcher --packs
```

## Darling — why it is optional

Darling is not in Debian. It has to be built from source.
That build needs about **5 GB of disk and 4 GB of RAM** and takes
a long time. That is why it is NOT in the ISO build by default,
and why it is an on-demand `mac` pack instead.

If you want it on an installed system, run:

```bash
sudo ./scripts/install-pack.sh mac
```

Read the warnings in that script first. Mac GUI support is still
experimental after you install it.

## Wave plan

- **Wave 1 — done in this folder:** lightweight scaffold, labwc
  configs, launcher, workflow, docs. No ISO yet.
- **Wave 2:** push to GitHub, run the first Actions build, fix the
  package names that fail, get a green build and a real ISO file.
  Measure the real ISO size and real boot RAM, and replace the
  targets above with measured numbers.
- **Wave 3:** boot test the ISO in a VM with KVM, test one .exe,
  one .apk and one .deb, test one on-demand pack install,
  write down what actually worked.
- **Wave 4:** installer polish, first-run setup, Waydroid GAPPS
  option, Darling test list.

## Licence and credit

- Debian, labwc, Wine, Proton, Waydroid and Darling are free and
  open source, each under its own licence.
- This project only glues them together. It does not copy
  Windows, macOS or Android. You still need your own licences
  for the apps you run.
