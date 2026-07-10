# MacToys

A native menu bar utility suite for macOS, inspired by [Microsoft PowerToys](https://github.com/microsoft/PowerToys).

## Why this exists

I used PowerToys on Windows for years — FancyZones for window layouts, PowerToys Run as a launcher, PowerRename for bulk file renames, the color picker, all of it. It became part of how I used a computer day to day. When I moved over to the Mac environment, I went looking for an equivalent and came up empty — nothing pulled together that same set of small, focused productivity tools into one place, at least nothing I could find. So I built MacToys: a from-scratch, native reimplementation of as much of the PowerToys module list as macOS's application frameworks reasonably allow, adapted to how window management, permissions, and system integration actually work on this platform rather than a straight port.

Not every module made the trip over 1:1 — some overlap with things macOS already does natively, and a few need private, undocumented system APIs that turned out to be too unreliable to ship. Those are called out below.

## Modules

### Window Management
- **Window Zones** — FancyZones-style layouts. Hold `⌥` and drag a window to snap it into a zone, or use `⌃⌥` + arrow keys / U / I / J / K for edge, corner, maximize, and center snapping.
- **Crop And Lock** — `⌃⌥C` creates a live thumbnail preview of the focused window. Preview-only (not click-through) — macOS has no window-reparenting API like PowerToys uses on Windows.
- **Grab And Move** — Hold `⌃⌘` and drag anywhere inside a window to move or resize it, without needing to grab the title bar.

### Input & Trackpad
- **Touchpad Haptics** — Taptic Engine clicks for trackpad scroll and pinch-zoom gestures, like a physical scroll wheel.
- **Keyboard Manager** — System-wide 1:1 key remapping (e.g. Caps Lock → Escape).
- **Mouse Utilities** — Find My Mouse: tap Control twice quickly to flash a ring around the cursor.
- **Advanced Paste** — `⌘⇧V` opens a menu to paste clipboard text reformatted as plain text, case conversions, JSON, lists, or an AI-transformed variant (via your own Anthropic API key, stored in Keychain). Includes a clipboard history submenu of your last 20 copied items.

### Utilities
- **Color Picker** — `⌃⌥P`, a system-wide eyedropper for sampling colors from anywhere on screen.
- **Text Extractor** — `⌃⌥E`, OCR any region of the screen straight to the clipboard.
- **Image Resizer** — `⌃⌥R`, batch-resize images currently selected in Finder.
- **PowerRename** — `⌃⌥M`, bulk rename files with search/replace, regex, and a live preview.
- **Peek** — `⌃⌥Q`, preview a selected file's contents without opening an app (wraps macOS's built-in Quick Look).
- **New+** — `⌃⌥N`, create files and folders from your own template set.
- **File Locksmith** — `⌃⌥L`, see which processes have a Finder-selected file open.

### System
- **Awake** — Keep the Mac awake without touching Energy Saver settings.
- **Command Not Found** — Suggests a Homebrew package to install when a shell command isn't found.
- **Environment Variables** — Manage shell environment variables in named, swappable profiles.
- **Hosts File Editor** — Edit `/etc/hosts` with validation, comments, and one-click enable/disable.
- **Light Switch** — Switch between light and dark appearance on a schedule.

### Productivity
- **Command Palette** — `⌥Space`, a fast launcher for commands, apps, and tools.
- **Shortcut Guide** — `⌃⌥G`, look up keyboard shortcuts for the frontmost app, read live from its own menu bar.
- **Workspaces** — `⌃⌥W`, save a set of apps and window positions, then relaunch the whole layout with one click.
- **ZoomIt** — `⌃⌥Z`, freeze-frame screen zoom with click-to-pan and red-ink annotation, for walking through something on a call or in a demo.

### Not included

A few PowerToys modules were deliberately left out rather than shipped half-working:

- **Always On Top** and **Power Display** (external monitor brightness/contrast) both need undocumented, private macOS APIs that proved too unreliable to depend on.
- **Quick Accent** was skipped because macOS already does this natively — press and hold a letter key to see accent options.
- **Finder Add-ons** (a Quick Look/Finder Sync extension) needs a full Xcode project target rather than a Swift Package, so it's out of scope for this build.

## Requirements

- macOS 14 (Sonoma) or later
- Xcode Command Line Tools (for `swift build`)

## Building

```sh
git clone https://github.com/dotMALEX/MacToys.git
cd MacToys
./build.sh
open MacToys.app
```

`build.sh` builds a release binary and assembles/code-signs `MacToys.app`. Pass `--dmg` to also produce an installer disk image.

On first launch, MacToys will prompt for the permissions it needs — Accessibility and Input Monitoring are required for most modules; Screen Recording is needed for Crop And Lock, Text Extractor, and ZoomIt; a few modules that talk to Finder need Automation access.

## Architecture

Each module implements a small `MacToysModule` protocol (`start()` / `stop()` / a SwiftUI settings view) and is toggled independently from the settings window. See `Sources/MacToys/ModuleKit/ModuleCatalog.swift` for the full list and `Sources/MacToys/Modules/` for each module's implementation.
