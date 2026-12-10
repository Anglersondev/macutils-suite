# MacUtils Suite

**The all-in-one menu bar toolkit for Apple silicon Macs.** System monitor, fan control, window manager, app switcher, clipboard history, mouse and keyboard remapping, screenshots, screen recording and 80+ more tools in one native app. Install only the tools you use: everything else stays off and costs nothing.

- **Light.** About 25 MB of memory at rest and 0% CPU when idle. A tool you did not install runs no code.
- **Native.** Swift, SwiftUI and AppKit. No Electron, no web views, no background agents you did not ask for.
- **Private.** No account, no ads, no analytics. Your data stays on your Mac.
- **Free and open source.** GPL-3.0.
- **15 languages.** English, Português (Brasil), Español, Deutsch, Français, Italiano, Türkçe, Русский, Українська, Slovenčina, 日本語, 한국어, 简体中文, 繁體中文 (台灣), 繁體中文 (香港).

Requires an Apple silicon Mac (M1 or later) with macOS 14 Sonoma or later.

## Install

1. Download the latest `MacUtilsSuite-<version>.dmg` from [Releases](../../releases/latest).
2. Open it and drag **MacUtils Suite** to **Applications**.
3. Open the app. On first launch macOS may ask you to confirm in **System Settings › Privacy & Security › Open Anyway**.
4. Pick a starter pack or choose your tools one by one in **Settings › Features**.

The app updates itself from this repository's releases.

## What is inside

Every item below is a separate feature you can install, switch off or remove at any time.

### System monitor

- **CPU, GPU, memory, network, disk and power** in the menu bar and in a compact panel, with history graphs.
- **CPU temperature done right**: the average of the CPU sensors by default, the hottest sensor for alerts, and a selector if you prefer the peak. A full list of every temperature sensor is one click away.
- **Fan control** with automatic curves, a maximum cooling button and a protected helper that always hands the fans back to macOS.
- **Process list in plain language**: `mds_stores` reads as "Spotlight indexing", with a line on what it does and whether a high reading is expected.
- **Connected devices** at a glance, with battery levels when a device reports them.

### Windows and Dock

- **App and window switcher** (Alt-Tab style) with live previews.
- **Dock previews** and click-to-minimize on Dock icons.
- **Window snapping and layouts** by shortcut, by dragging to screen edges or by gesture.
- **Window maximizer**, automatic quit for apps with no windows, and fixed order for Spaces.

### Mouse and keyboard

- **Mouse button shortcuts**: give any button or side wheel a shortcut. It also recognises side buttons that a mouse sends as keys or media commands, which most tools cannot see.
- **Key remapping**: turn any key into another key or shortcut. Press the key, press what it should become, done.
- **Scroll tools**: reverse the mouse wheel without touching the trackpad, smooth scrolling, linear scrolling, scroll speed, horizontal scroll and scroll to zoom.
- **Pointer tools**: acceleration off, back and forward on the side buttons, three finger middle click, focus follows mouse, per-app exceptions.
- **Super Key**: turn Caps Lock or a right modifier into a hyper key.
- **Text snippets**, key and click debounce for worn switches, and protection against quitting by accident with ⌘Q.

### Clipboard and files

- **Clipboard history** kept on your Mac, with search, and paste as plain text.
- **Finder extras**: cut and paste files, rename with Return, New File in the context menu.
- **Shelf**: drop files on the menu bar to hold them. A **link cleaner** strips tracking junk from copied links, and a disk image installer puts apps in place for you.

### Sound

- **Per-app volume mixer**, output switcher, device priority, a global microphone mute and a block for music apps that open on their own.

### Energy and display

- **Keep awake**, brightness for external monitors, extra brightness on XDR displays and Bluetooth off during sleep.

### Tools

- **Screenshots** with annotation, scrolling capture, OCR and a colour picker.
- **Screen recorder** with GIF and video export.
- **Command bar**, quick launcher, radial menu, quick toggles and a scratchpad.
- **Cleaner** and **app uninstaller** that also removes leftovers.
- **Homebrew** and app update manager, port manager, process killer, cleaning mode for wiping the keyboard, camera preview, media tools and wallpaper.

### Notch

- A **Dynamic Island for the Mac notch**: now playing with lyrics and queue, calendar, timers, notifications, downloads, live equalizer, gestures and more.

## Permissions

MacUtils Suite asks for a permission only when a tool you installed needs it, and tells you which tool is asking. See [docs/PERMISSIONS.md](docs/PERMISSIONS.md) and [docs/PRIVACY.md](docs/PRIVACY.md).

| Permission | Used by |
| --- | --- |
| Accessibility | Window tools, switcher, mouse and keyboard tools |
| Input Monitoring | Mouse buttons that are sent as keys |
| Screen Recording | Screenshots, recorder, window previews |
| Full Disk Access | Cleaner and uninstaller |

Trouble with a permission or a tool? See [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md).

## Build from source

```sh
./Tools/setup-signing.sh   # once: a stable local signature, so macOS keeps your permissions across builds
./build.sh                 # release build in build/stage
./build.sh --install       # build and install into /Applications
./build.sh --test          # run the test suite
./Tools/make-dmg.sh        # package the built app as a DMG
```

You need the Xcode Command Line Tools. There are no third-party dependencies.

## Uninstall

Use **Settings › Advanced › Uninstall**, or run `./Tools/uninstall.sh`. Both remove the app, its helper and its settings.

## License

GPL-3.0-or-later. See [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
