<div align="center">

<img src="Resources/Brand/AppIcon-Default.png" width="128" height="128" alt="MacUtils Suite icon">

# MacUtils Suite — System Monitor & Window Manager for Mac

**Monitor your Mac, organize your workspace and keep everyday tools one click away.**<br>
MacUtils Suite is a free, open-source toolkit for Apple silicon Macs, developed by Anglerson.
Choose from **96 individually installable modules** for system monitoring, window layouts,
Finder, screenshots, clipboard history, Pomodoro, mouse and keyboard controls, sound and more.
Its native Swift, SwiftUI and AppKit interface brings these tools together in the menu bar.

[![Download MacUtils Suite](https://img.shields.io/badge/Download-MacUtils%20Suite-2f6fde?style=for-the-badge)](https://github.com/Anglersondev/macutils-suite/releases/latest)

[Support development with a donation](https://pixgg.com/Anglerson)

![macOS 14+](https://img.shields.io/badge/macOS-14%2B-111?logo=apple)
![Apple silicon](https://img.shields.io/badge/Apple%20silicon-M1%20or%20newer-111)
![Swift](https://img.shields.io/badge/Swift-SwiftUI%20%2B%20AppKit-F05138?logo=swift&logoColor=white)
![License](https://img.shields.io/badge/license-GPL--3.0-2f6fde)
![Languages](https://img.shields.io/badge/languages-15-4a4a4a)

[Download](#install) · [Features](#features) · [Screenshots](#screenshots) · [Permissions](#permissions-and-privacy) · [FAQ](#faq) · [Support](#support-development) · [Português](#em-português)

<img src="docs/screenshots/01-features-list.png" width="860" alt="MacUtils Suite Settings, Features page, list of installable tools">

</div>

## What's new in 1.1.1

- Everything from Vorssaint Utils 3.4.7: choose which apps show Dock previews, paste plain text from Clipboard History, copy screenshots from Recent Captures and cancel a capture from its countdown.
- Lower CPU use in the menu bar metrics, the volume mixer and App Switcher, plus fixes for keys and clicks while the app is busy, Super key, Quit on Close, Dynamic Island on macOS 27 and Keep Awake's power rule.
- Catalan, Czech and Dutch interface languages. Tools that exist only in MacUtils Suite show English in them for now.

## What's new in 1.1

- A maintenance release. Four background checks (the Kill Process list, the App Switcher's backup window check, the AirPlay route check and the open Dock Preview refresh) let macOS group their timers with other wakeups, which lowers idle energy use.

## What's new in 1.0

- The first-run setup has a new layout with a step sidebar, three optional starting presets, a searchable module list, and a permissions page based on your selection.
- The active Keep Awake icon in the macOS menu bar defaults to blue. You can choose its color in Settings.
- Keep Awake uses a blue active state in Dynamic Island.
- Open the redesigned DMG and follow the blue arrow from MacUtils Suite to Applications.
- Open **Key Remapping → Detect key**, press a key or a combination with or without Fn, and assign a shortcut, a macOS action or a MacUtils tool. The settings page shows when rules are paused. Choose **Close and test** to try a saved mapping outside Settings.
- Start a Pomodoro in **Breaks** with configurable focus, short breaks, long breaks and rounds. Hide the floating countdown while the session keeps running.
- Enable **Show × on thumbnails** in **Dock Preview** to close one window from its preview.
- Switch between **Week** and **Month** directly in the Dynamic Island calendar.
- Settings makes better use of wide windows. Search scrolls to the requested section without flashing a colored overlay. Uninstall a module from the bottom of its own page, and close Settings to release the window and its previews after a short delay.
- Search the Radial Menu action picker for MacUtils tools or macOS actions, including Mission Control and native screenshots.
- Customize Dynamic Island with background color presets, a custom color, open-island transparency, and separate resting glass controls. The layout editor previews your open background as you change it.
- On the Logitech Pebble Keys 2 K380s, the physical Desktop/F4 key can report F11. Record the physical key you want to use, then assign **Mission Control** to the detected input. Record Fn + F8 if the keyboard sends a separate F8 signal. Inputs that send the same signal share a rule. Allow Input Monitoring to detect supported HID controls.
- Open **Window Layout → Visual Window Organizer** to move and resize windows by dragging their thumbnails. Arrange them in one step, undo the arrangement, or save a layout for later. The organizer uses Accessibility. Screen Recording enables thumbnail images.
- Open the **Capture** menu to use MacUtils Suite or macOS capture controls in one place. Enable temporary captures to copy the image or select text in the preview. Choose **Save** to keep the file.
- Install **Window Grid**, **Focus Modes**, **Presentation Mode**, **Translate from Screen**, **Floating Window**, **Shortcut Cheat Sheet**, **Screen Ruler** or **Break Reminders** individually in **Features**.
- In **Monitor**, stack pairs of readings in the menu bar, including battery and memory. Mouse settings bring tracking speed and button mappings together. Keyboard remapping includes a visual keyboard.

## Why MacUtils Suite

MacUtils Suite combines open-source foundations with Anglerson’s redesigned interface, expanded window organizer and optional workflow tools. Its feature catalog lets you build a setup around the way you use your Mac.

- **Native and modular.** Built with Swift, SwiftUI and AppKit. Uninstalled modules stay unloaded at launch, and the monitor samples readings according to visible metrics and enabled alerts. Remove a module and restart to release its loaded components.
- **A redesigned interface.** Blue tile branding, colored categories, expandable navigation, grouped controls and consistent highlights carry through Settings, panels, capture tools and onboarding.
- **A workspace you can restore.** Drag window thumbnails to move and resize them, arrange a display in a grid, columns or a cascade, undo changes and save layouts across displays.
- **Finder tools built in.** Create files from the context menu, cut and paste, rename with Return, set new-window sizes and choose tabs, bars, folder ordering and view preferences.
- **Capture, extract and keep things in view.** Annotate screenshots, recognize text, translate a selected area, record the screen or keep part of another window floating above your work.
- **Everyday workflow tools.** Set up Work, Meeting or Game modes, prepare a presentation, reveal app shortcuts, measure the screen and schedule break reminders.
- **Clear system readings.** Compare average and hottest CPU temperatures, inspect individual sensors and see background processes described in plain language.
- **Free and open source.** GPL-3.0-or-later, with source code, build instructions and credited upstream projects.
- **18 languages.** English, Português (Brasil), Español, Català, Deutsch, Français, Italiano, Nederlands, Türkçe, Русский, Українська, Slovenčina, Čeština, 日本語, 한국어, 简体中文, 繁體中文 (台灣), 繁體中文 (香港).

## Screenshots

The screenshots below show the blue interface in English, in light and dark appearances. MacUtils Suite also supports Portuguese (Brazil) and 13 other languages.

| Features | Monitor |
| --- | --- |
| ![English settings showing the installable macOS utility modules](docs/screenshots/01-features-list.png) | ![English monitor settings with menu bar modules](docs/screenshots/05-monitor-settings.png) |
| Choose tools individually and search by name. | Arrange CPU, GPU, memory, battery and other readings. |

| Mouse and trackpad | Features in cards view |
| --- | --- |
| ![English mouse settings showing tracking speed and a DPI estimate](docs/screenshots/06-mouse-buttons.png) | ![English Features page in cards view](docs/screenshots/02-features-cards.png) |
| Preview mouse sensitivity using current and desired DPI. | Browse optional tools as cards. |

| Window layout | Dark appearance |
| --- | --- |
| ![English window layout settings with blue accents](docs/screenshots/07-window-layout.png) | ![English Features cards with the blue dark appearance](docs/screenshots/08-features-dark.png) |
| Configure window placement, snapping and shortcuts. | The blue accent adapts to dark windows and panels. |

| Keyboard actions | Saved keyboard rules |
| --- | --- |
| ![English key remapping selector with searchable system actions for F11](docs/screenshots/09-key-remap-actions.png) | ![English key remapping showing F11 mapped to Mission Control and Close and test](docs/screenshots/10-key-remap-rules.png) |

| Dynamic Island | Radial Menu |
| --- | --- |
| ![English Dynamic Island appearance controls showing blue and transparency presets](docs/screenshots/11-dynamic-island.png) | ![English Radial Menu editor with a native macOS screenshot action](docs/screenshots/12-radial-menu.png) |
| Adjust the open island’s background and the glass it uses when closed. | [See the searchable action picker](docs/screenshots/13-radial-action-picker.png). |

| Break reminder | Floating Pomodoro |
| --- | --- |
| ![Compact English break reminder with Take a break, In 5 min and Skip](docs/screenshots/14-break-reminder.png) | ![Floating focus timer with pause and dismiss controls](docs/screenshots/15-pomodoro-countdown.png) |
| Preview the corner reminder or choose full screen in Breaks. | [See the Pomodoro settings](docs/screenshots/16-pomodoro-settings.png). |

| First launch | Choose your modules |
| --- | --- |
| ![English first-run setup with the new step sidebar and language picker](docs/screenshots/18-setup-welcome.png) | ![English setup with Essentials, Windows and Battery and quiet presets](docs/screenshots/19-setup-features.png) |
| Pick a language and continue through setup. | Browse individual modules or choose a preset. [See the permissions step](docs/screenshots/20-setup-permissions.png). |

![Blue MacUtils Suite installer in Finder with the Applications shortcut](docs/screenshots/17-installer.png)

## Features

Every item below is a separate tool you can install, switch off or remove at any time in **Settings › Features**.

### System monitor

- **CPU, GPU, memory, network, disk and power** in the menu bar and in a compact panel, with history graphs.
- **Menu bar modules you arrange.** Add, remove and reorder readings as a list or as cards. Stack any two readings, including battery and memory, and choose their order. Hide the app icon when the readings are visible.
- **CPU temperatures.** The menu bar shows the CPU average by default. Choose the hottest reading in Monitor settings, or open the CPU detail to compare both. Temperature alerts use the peak when available. Open the sensor list to see individual readings.
- **Memory** used, app memory and pressure, with a colored pressure dot in the menu bar.
- **Alerts** when CPU load stays high, the CPU or battery runs hot, memory pressure climbs or the battery runs low.
- **Fan control** (beta) with fan speed readings, automatic curves and maximum cooling. Manual control and curves require the MacUtils Suite helper in macOS **System Settings → General → Login Items & Extensions → Background App Activity**. The helper returns control to macOS when it disconnects.
- **Process list that explains itself.** Each system process has a line on what it does and whether a high reading is expected.
- **Battery, power and charging**, battery of your mouse, keyboard and headphones, and connected devices.

### Windows and Dock

- **App and window switcher** with live previews, an Alt-Tab style replacement for ⌘Tab.
- **Window snapping and layouts** by shortcut, by dragging to a screen edge or by gesture. In the Visual Window Organizer, drag a miniature to move the real window or pull its highlighted corner to resize it.
- **Dock previews** when you hover an icon, and **click a Dock icon to minimize** or cycle its windows.
- **Green button maximizes** instead of entering full screen.
- **Quit apps when their last window closes**, and a fixed order for Spaces.
- **Hide menu bar icons** behind an arrow, with optional auto-hide, and **menu bar controls**: Keep awake, microphone, Night Shift, volume, brightness and quick toggles, each with its own icon.
- **Window grid.** Every open window as an equal-size tile, grouped by app, in one sheet. Arrow keys and Return pick one, Esc closes. An optional install in Features.

### Mouse and keyboard

- **Mouse button actions.** Give any button or side wheel a keyboard shortcut or pick a system action from a list: Show Desktop, Mission Control, Launchpad, switch Spaces, Spotlight, lock screen, screenshots, media keys, browser tabs, window layouts, open an app or a website. It also recognises side buttons that a mouse sends as keys or media commands, which most tools cannot see.
- **Reverse the mouse wheel** without touching the trackpad direction, **smooth scrolling**, linear scrolling, scroll speed, horizontal scroll and scroll to zoom.
- **Pointer tools.** Acceleration off, back and forward on the side buttons, three finger middle click, focus follows mouse, per-app exceptions.
- **DPI sensitivity estimate.** Enter your current and desired mouse DPI to see the ratio and preview an approximate macOS tracking speed before applying it.
- **Key remapping.** Map a key or combination to another key, a shortcut or an action such as Mission Control. The action picker also offers window layouts, app tools, websites and apps. Fn–Delete can be recorded as Forward Delete on either side of a rule. Changes take effect when Settings loses focus, without restarting the app.
- **Super Key.** Caps Lock or a right modifier becomes a hyper key.
- **Text snippets**, debounce for worn mouse switches and double key presses, and protection against quitting by accident with ⌘Q.

### Clipboard and files

- **Clipboard history** stored on your Mac, with search, and **paste as plain text**.
- **Finder extras.** Cut and paste files, rename with Return, **New File** in the right-click menu.
- **Finder your way.** A fixed size for new Finder windows, tabs, path bar, status bar, default view, folders first, hidden files and more. Everything goes back as it was on uninstall.
- **Shelf.** Drop files on the menu bar to hold them while you move between apps.
- **Link cleaner** that strips tracking parameters from copied links, and a **disk image installer** that puts apps in place for you.

### Sound

- **Per-app volume mixer** with pinning and custom order.
- **Output switcher** by shortcut, **preferred device priority**, a **global microphone mute** and a **block for music apps** that open on their own.

### Energy and display

- **Keep awake.** Keep the Mac and the screen on for a set time, until a time of day, or automatically while charging, with an external display or while chosen apps run.
- **Brightness for external monitors** and **extra brightness** on XDR displays.
- **Bluetooth off during sleep.**
- **Night Shift** on or off and its warmth, from Settings or the panel.
- **Screen resolution** with the HiDPI modes System Settings hides. A new mode goes back on its own after 15 seconds unless you keep it.

### Tools

- **Screenshots** with annotation, scrolling capture, **text recognition (OCR)** and QR codes. Native macOS captures can be temporary. Copy the image or select text in the preview window, then close to discard, or click Save to keep the file.
- **Mac screenshots, supercharged.** Keep using ⌘⇧3, ⌘⇧4 and ⌘⇧5. After each capture a small panel lets you drag, copy, copy the text, edit, pin, AirDrop or delete it. Recordings get trim, GIF and export.
- **Screen recorder** with GIF and video export, and **media tools** to compress videos, images and GIFs.
- **Command bar**, quick launcher, radial menu, quick toggles and a scratchpad.
- **Cleaner** for caches and junk, and an **app uninstaller** that also removes leftovers.
- **Homebrew** and app update manager, port manager, process killer, colour picker, camera preview, wallpaper and a cleaning mode that locks the keyboard and screen while you wipe them.
- **Modes.** Work, Meeting or Game in one click: open and quit apps, hide the rest, restore a saved window layout and run a Shortcuts shortcut, such as a Focus.
- **Presentation mode.** Hides desktop icons, the Dock and other apps and keeps the display on, then puts everything back.
- **Translate from screen.** Select any area and read it in your language, translated on the Mac (macOS 15 or later).
- **Floating window.** Pin a live copy of part of any window above everything else, picture-in-picture style.
- **Shortcut cheat sheet.** Hold ⌘ for a moment to see every keyboard shortcut of the app in front.
- **Screen ruler** in points or pixels, and **Breaks** with quiet reminders, a Pomodoro and an optional floating countdown.

The new optional tools start uninstalled. Install them individually in Features. Removing a tool stops its service, and restarting releases any components already loaded during the session.

### Dynamic Island for the notch

- A **Dynamic Island for the MacBook notch**: now playing with lyrics and queue, calendar, timers, notifications, downloads, live equalizer, gestures and more.

## One app instead of many

MacUtils Suite does the everyday job of these single-purpose apps. They are great apps; this is for people who want one place and one update.

| Job | Often done with |
| --- | --- |
| Menu bar system monitor, temperatures, fans | Stats, iStat Menus, Macs Fan Control |
| Window snapping and layouts | Rectangle, Magnet |
| App and window switcher | AltTab |
| Mouse buttons, reverse scroll, smooth scroll | Mos, LinearMouse, SteerMouse |
| Clipboard history | Maccy, Paste |
| Keep awake | Amphetamine, Caffeine |
| External monitor brightness | MonitorControl |
| Per-app volume | SoundSource, Background Music |
| Screenshots with annotation and OCR | CleanShot X, TextSniper |
| App uninstaller and cleaner | AppCleaner |
| Notch Dynamic Island | NotchNook |

Names belong to their owners. MacUtils Suite is not affiliated with any of them.

## Install

1. Download the latest `MacUtilsSuite-<version>.dmg` from **[Releases](https://github.com/Anglersondev/macutils-suite/releases/latest)**.
2. Open it and drag **MacUtils Suite** to **Applications**.
3. Open the app. The first time, macOS may ask you to confirm in **System Settings › Privacy & Security › Open Anyway**.
4. Pick a starter pack or choose tools one by one in **Settings › Features**.

The app updates itself from this repository's releases.

**Requirements:** a Mac with Apple silicon (M1 or later) and macOS 14 Sonoma or later. Intel Macs are not supported.

## Permissions and privacy

MacUtils Suite asks for a permission only when a tool you installed needs it. Installing such a tool opens the macOS prompt right away and the app notices as soon as you allow it, no restart needed.

| Permission | Used by |
| --- | --- |
| Accessibility | Window tools, switcher, mouse and keyboard tools |
| Input Monitoring | Mouse buttons that are sent as keys |
| Screen Recording | Screenshots, recorder, window previews |
| Full Disk Access | Cleaner and uninstaller |

Nothing leaves your Mac. Details in [docs/PERMISSIONS.md](docs/PERMISSIONS.md) and [docs/PRIVACY.md](docs/PRIVACY.md).

## FAQ

**Does installing more tools make the app heavier?**
Resource use depends on the modules and settings you enable. Uninstalled modules stay unloaded at launch. Removing a module stops its service, and restarting releases any components already loaded during the session. The monitor samples the readings needed by the menu bar, open panels and enabled alerts.

**Will it slow down my Mac?**
The app uses native controls, on-demand tools and selective sensor sampling to limit background work. CPU and memory usage vary with the tools you enable, the sampling interval and your hardware. Screen recording, live window previews and media conversion do more work while active.

**Why does macOS say the app is from an unidentified developer?**
Releases are signed but not notarized by Apple yet. Use **Open Anyway** once in Privacy & Security, or build it yourself from source.

**How do I uninstall it?**
**Settings › Advanced › Uninstall**, or run `./Tools/uninstall.sh`. Both remove the app, its helper and its settings.

**Something does not work.**
See [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md) or open an issue.

## Build from source

```sh
./Tools/setup-signing.sh   # once: a stable local signature, so macOS keeps your permissions across builds
./build.sh                 # release build in build/stage
./build.sh --install       # build and install into /Applications
./build.sh --test          # run the test suite
./Tools/make-dmg.sh        # package the built app as a DMG
```

You need the Xcode Command Line Tools. There are no third-party dependencies.

## Em português

**MacUtils Suite** é um monitor do sistema e gerenciador de janelas gratuito para Mac com Apple silicon. Acompanhe o uso e a temperatura da CPU, a memória, a GPU e a bateria na barra de menus. O app também inclui encaixe de janelas, histórico da área de transferência, captura de tela com OCR, remapeamento de mouse e teclado e controle de volume por app.

- **Instale só o que usar.** Cada recurso é instalado à parte. O que você não instalou não roda, não pede permissão e não gasta memória.
- **Nativo e modular.** Feito em Swift, SwiftUI e AppKit. Os módulos desinstalados ficam sem carregar na abertura, e o monitor coleta as leituras necessárias para os recursos em uso.
- **Privado.** Sem conta, anúncios ou rastreamento. O monitor e o gerenciador de janelas funcionam localmente.
- **Em português**, e em mais 17 idiomas.

Em **Layout de janelas → Organizar janelas visualmente**, arraste a miniatura para mover a janela ou puxe o canto inferior direito para redimensionar. Em **Prints do Mac turbinados**, ative os prints temporários para copiar e fechar. O botão **Salvar** fica na miniatura e na prévia em tela cheia. Para copiar parte do texto, selecione as palavras na imagem e pressione ⌘C.

Em **Ajustes → Monitor → Temperatura da CPU**, escolha **Média** ou **Mais quente**. O detalhe da CPU mostra as duas leituras.

Em **Mouse e teclado → Remapear teclas**, use **Detectar** para gravar a tecla física e escolher uma ação. No Pebble K380s, o F4 sem Fn pode aparecer como F11. Use **Fechar e testar** para experimentar a regra fora dos Ajustes.

**Como instalar:** baixe o `.dmg` em [Releases](https://github.com/Anglersondev/macutils-suite/releases/latest), arraste para Aplicativos e abra. Na primeira vez, confirme em **Ajustes do Sistema › Privacidade e Segurança › Abrir Mesmo Assim**. Requer Mac com Apple silicon (M1 ou mais novo) e macOS 14 ou mais novo.

## Support development

If MacUtils Suite is useful to you, you can support its development with a voluntary donation. [Donate to Anglerson via PixGG](https://pixgg.com/Anglerson).

International supporters can check the available currencies and payment methods at checkout. PixGG offers international credit card payments. [Payment terms](https://pixgg.com/termos-de-uso).

## Contributing

Bug reports, translations and pull requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md), [SECURITY.md](SECURITY.md) and [SUPPORT.md](SUPPORT.md).

## License

GPL-3.0-or-later. See [LICENSE](LICENSE).

### Credits

| Project | Author | Used for | License |
|---|---|---|---|
| [Vorssaint Utils](https://github.com/vorssaint/vorssaint-utils) | Vorssaint | The base of the app's features | GPL-3.0 |
| [Stats](https://github.com/exelban/stats) | Serhiy Mytrovtsiy | Sensor names for temperatures and fans | MIT |
| Performance Monitor | inequitas | Plain-language process descriptions | MIT |
| [cgif](https://github.com/dloebl/cgif) | Daniel Löbl | GIF export in the screen recorder | MIT |
| [Mac Input Mapper](https://github.com/Anglersondev/mac-input-mapper) | Anglerson | Reference for recording keyboard signals | MIT |

Full license details are in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
