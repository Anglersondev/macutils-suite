<div align="center">

<img src="Resources/Brand/AppIcon-Default.png" width="112" height="112" alt="MacUtils Suite icon">

# MacUtils Suite

### 98 free Mac tools in one menu bar app

System monitor, window manager, Dynamic Island, clipboard history, key remapping, screenshots with OCR and volume per app.<br>
Install only the tools you want. Free, open source and made for Apple silicon, with a first version for Intel.

[![Download MacUtils Suite](https://img.shields.io/badge/Download_for_Mac-1.1.2-2f6fde?style=for-the-badge&logo=apple)](https://github.com/Anglersondev/macutils-suite/releases/latest)

![macOS 14 or later](https://img.shields.io/badge/macOS-14%2B-111?logo=apple)
![Apple silicon](https://img.shields.io/badge/Apple%20silicon-M1%20or%20newer-111)
![Intel](https://img.shields.io/badge/Intel-beta-777)
![Swift](https://img.shields.io/badge/Swift-SwiftUI%20%2B%20AppKit-F05138?logo=swift&logoColor=white)
![License GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-2f6fde)
![18 languages](https://img.shields.io/badge/languages-18-4a4a4a)

**[Website](https://anglersondev.github.io/macutils-suite/)** · **[All 98 tools](https://anglersondev.github.io/macutils-suite/features/)** · [Compare](https://anglersondev.github.io/macutils-suite/compare/) · [Install](#install) · [Permissions](#permissions-and-privacy) · [FAQ](#faq) · [Português](#em-português) · [Donate](#support-development)

<a href="https://anglersondev.github.io/macutils-suite/"><img src="docs/assets/hero.webp" width="960" alt="MacUtils Suite on a Mac: Monitor settings, the menu bar panel with CPU and GPU temperatures, and the Dynamic Island playing music"></a>

</div>

## Why MacUtils Suite

Most Macs end up with one small app for each job. MacUtils Suite puts those jobs in one place, with one set of permissions and one updater.

- **Only what you use.** Each tool installs on its own. The ones you leave out are not loaded, ask for no permission and stay out of the menus.
- **Native.** Built with Swift, SwiftUI and AppKit, with no third-party dependencies.
- **Private.** No account, telemetry or tracking.
- **Free and open source.** GPL-3.0-or-later, with no ads, subscription or paid tier.
- **18 languages.** English, Português (Brasil), Español, Català, Deutsch, Français, Italiano, Nederlands, Türkçe, Русский, Українська, Slovenčina, Čeština, 日本語, 한국어, 简体中文, 繁體中文 (台灣) and 繁體中文 (香港).

## Take a look

### See what your Mac is doing

CPU, memory, temperatures, network, disk and battery in the menu bar. One click opens graphs, memory pressure and the apps behind the numbers.

**Fans that look after themselves.** Choose **Automatic** in Fan Control once, and the fans speed up as the Mac heats up, before it gets too hot. It needs a helper that some Macs block.

**Free Up RAM.** See which apps hold the most memory, quit or restart them, and read how much came back. No placebo "clean memory" button.

<img src="docs/assets/menu-bar-system-monitor.webp" width="760" alt="Menu bar panel in light and dark mode, with CPU and GPU temperature, usage graphs and memory pressure">

<img src="docs/assets/free-up-ram.webp" width="760" alt="Free Up RAM with the memory pressure, a plain answer on whether the Mac needs memory, and the apps using the most RAM with Quit and Restart buttons">

### Put the notch to work

An optional Dynamic Island with music, controls, system readings, timers, calendar and a shelf for files. It also works on displays without a notch.

With nothing playing, it opens the player you choose:

| Option | What it opens |
| --- | --- |
| Music sites | YouTube Music, YouTube, Spotify, Deezer, Amazon Music, SoundCloud and TIDAL |
| Music apps on your Mac | Apple Music, Spotify and other installed music apps |
| Any other app | The app you pick |
| Custom link | The website address you paste |

More options are coming soon. Click the player's name in the island to change it, or use **Settings › Dynamic Island › Content › Now Playing**.

**Mini player.** Watch a video in a small window fixed to the top of the screen, over your other windows. Drag its edges to any size, slide it along the top, or fold it into a small tab that keeps playing. It opens YouTube, YouTube Music, Instagram, TikTok or any link you paste, and can show only the video. Some sites ask you to sign in. It is an optional extension: install **Mini player** in **Settings › Features › Dynamic Island**, then open it from Controls in the island.

<img src="docs/assets/mini-player.webp" width="860" alt="The mini player open under the menu bar, and folded into a small tab that keeps playing">

<img src="docs/assets/dynamic-island.webp" width="860" alt="Four sections of the Dynamic Island on a Mac: now playing, controls, system readings and a timer">

### Reach any action in a second

Open a wheel of your favorite actions around the pointer, or type in the command bar to find apps, convert units and do the math.

<img src="docs/assets/radial-menu-command-bar.webp" width="860" alt="The radial menu with media, screenshot and folder actions, next to the command bar converting 100 km to miles">

### Arrange windows, keys and buttons your way

| Window switcher | Window layout |
| --- | --- |
| ![Window switcher settings with three layouts: window previews, large icons and a simple list](docs/assets/window-switcher.webp) | ![Window layout settings with the window organizer and the window grid](docs/assets/window-layout.webp) |
| Switch between windows with live previews. | Snap windows, open the organizer or see them all in a grid. |

| Key remapping | Mouse and trackpad |
| --- | --- |
| ![Key remapping with an on-screen keyboard and rules that show the desktop and open Mission Control](docs/assets/key-remapping.webp) | ![Mouse and trackpad settings with tracking speed, acceleration and extra buttons](docs/assets/mouse-settings.webp) |
| Give any key another key, a shortcut or an action. | Reverse the wheel, turn off acceleration, choose the pointer speed and use every button. |

### Set it up in a minute

| Features | Dark mode |
| --- | --- |
| ![Features page with tools shown as cards and three ready-made bundles](docs/assets/features.webp) | ![Features page in dark mode](docs/assets/features-dark.webp) |
| Start with a bundle or pick tools one by one. | Light, dark or the same as the system. |

<details>
<summary><b>More screenshots</b>: Monitor, Dynamic Island settings and first launch</summary>

| Monitor settings | Dynamic Island settings |
| --- | --- |
| ![Monitor settings with CPU, temperature, memory and network in the menu bar](docs/assets/monitor-settings.webp) | ![Dynamic Island settings with a preview of the player and YouTube Music chosen to open when nothing is playing](docs/assets/dynamic-island-settings.webp) |
| Choose and order the readings in the menu bar. | Choose the sections, and what opens when nothing is playing. |

<img src="docs/assets/setup.webp" width="640" alt="First launch, with Essentials, Windows and Battery and quiet bundles to choose from">

</details>

These pictures show version 1.1.2 in English. The song, its cover, the video and the app list in Free Up RAM are made up for the pictures.

## What's new in 1.1.2

- **Fans that start by themselves.** The new Automatic mode in Fan Control speeds the fans up as the Mac heats up, with full speed at 92 °C, and starts again after a restart or a wake. Fan Control is no longer marked as a beta.
- **Free Up RAM.** A new optional tool that shows the heaviest apps, quits or restarts them and measures the memory that came back.
- **Mini player at the top.** It is now fixed under the menu bar, folds into a small tab that keeps playing, and takes any size. It is also its own item to install, in **Settings › Features › Dynamic Island**.
- **Settings backup in iCloud Drive.** Turn it on in **Settings › Advanced** and your settings are saved in your own iCloud Drive whenever they change. After reinstalling, or on another Mac, choose **Restore from iCloud** in the same place. It is off until you turn it on. Scratchpad notes and clipboard history are never included.
- **A better Command Bar.** Find apps by their initials, search the web, and find files in your home folder.
- **Dynamic Island.** A timer with a ring and extra minutes, 15 second skips in long videos, quick menus, and fixes for music errors, battery notices and Pomodoro.
- **Lighter.** About 44 MB on disk, down from about 101 MB.
- **Intel Macs (beta).** A separate download, not tested on a physical Intel Mac yet.
- **Fixes** in Fan Control after an app update, screenshots of two displays, Finder options, screen recording, Window Grid, Modes, Breaks, Night Shift and Presentation Mode.

On 1.1.1, the app offers the update by itself. Your settings stay. The fan helper changed, so you may need to click **Allow control** in the Fan Control card once, and macOS may ask you to allow it in **System Settings › General › Login Items & Extensions**.

### Versions

| Version | Date | Summary |
| --- | --- | --- |
| **[1.1.2](https://github.com/Anglersondev/macutils-suite/releases/tag/v1.1.2)** (latest) | 2026-12-28 | Automatic fans, Free Up RAM, mini player at the top, iCloud settings backup, a lighter app and an Intel beta |
| [1.1.1](https://github.com/Anglersondev/macutils-suite/releases/tag/v1.1.1) (previous) | 2026-12-21 | Dock preview choices, plain-text paste, new languages and many fixes |
| [1.1](https://github.com/Anglersondev/macutils-suite/releases/tag/v1.1) | 2026-12-17 | Lower idle energy use |
| [1.0](https://github.com/Anglersondev/macutils-suite/releases/tag/v1.0) (first) | 2026-12-10 | First release |

Full details are in the [changelog](CHANGELOG.md).

## Features

You can install, switch off or remove each tool at any time in **Settings › Features**. New optional tools start uninstalled. The website has a [searchable list of all 98](https://anglersondev.github.io/macutils-suite/features/).

### System monitor

- **CPU, GPU, memory, network, disk and power** in the menu bar and in a compact panel, with history graphs.
- **Menu bar modules you arrange.** Add, remove and reorder readings as a list or as cards. Stack any two readings, including battery and memory, and choose their order. Hide the app icon when the readings are visible.
- **CPU temperatures.** The menu bar shows the CPU average by default. Choose the hottest reading in Monitor settings, or open the CPU detail to compare both. Temperature alerts use the peak when available. Open the sensor list to see individual readings.
- **Memory** used, app memory and pressure, with a colored pressure dot in the menu bar.
- **Alerts** when CPU load stays high, the CPU or battery runs hot, memory pressure climbs or the battery runs low.
- **Fan control** with fan speed readings, an Automatic mode that cools the Mac on its own, custom curves and maximum cooling. Automatic mode, manual control and curves require the MacUtils Suite helper in macOS **System Settings → General → Login Items & Extensions → Background App Activity**. The helper returns control to macOS when it disconnects.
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
- **Pointer tools.** Acceleration off with a pointer speed from 0.1× to 10×, back and forward on the side buttons, three finger middle click, focus follows mouse, per-app exceptions.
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
- **Command bar** that finds apps by their initials, files and actions, does the math and can search the web. Also a quick launcher, radial menu, quick toggles and a scratchpad.
- **Free Up RAM.** Shows memory pressure and the heaviest apps, quits or restarts them and measures the memory that came back.
- **Cleaner** for caches and junk, and an **app uninstaller** that also removes leftovers.
- **Homebrew** and app update manager, port manager, process killer, colour picker, camera preview, wallpaper and a cleaning mode that locks the keyboard and screen while you wipe them.
- **Modes.** Work, Meeting or Game in one click: open and quit apps, hide the rest, restore a saved window layout and run a Shortcuts shortcut, such as a Focus.
- **Presentation mode.** Hides desktop icons, the Dock and other apps and keeps the display on, then puts everything back.
- **Translate from screen.** Select any area and read it in your language, translated on the Mac (macOS 15 or later).
- **Floating window.** Pin a live copy of part of any window above everything else, picture-in-picture style.
- **Shortcut cheat sheet.** Hold ⌘ for a moment to see every keyboard shortcut of the app in front.
- **Screen ruler** in points or pixels, and **Breaks** with quiet reminders, a Pomodoro and an optional floating countdown.

Removing a tool stops it right away. Restart the app to free the memory it was using.

### Dynamic Island for the notch

- A **Dynamic Island for the MacBook notch**: now playing with lyrics and queue, calendar, timers, notifications, downloads, live equalizer, gestures, a mini player for web video and more. With nothing playing, its buttons open the music app or website you choose, such as Spotify, Apple Music or YouTube Music.

## One app instead of many

MacUtils Suite does the everyday job of these single-purpose apps. They are great apps, and often go deeper. The [comparison page](https://anglersondev.github.io/macutils-suite/compare/) says when to keep them.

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

The app checks this repository for new versions and can install them. To check a download yourself, compare `shasum -a 256` with the values on the [release page](https://github.com/Anglersondev/macutils-suite/releases/latest). The [install guide](https://anglersondev.github.io/macutils-suite/install/) covers permissions, updates and uninstalling.

**Requirements:** macOS 14 Sonoma or later, on a Mac with Apple silicon (M1 or later).

**Intel Macs (beta):** download the file that ends in `-intel.DMG`. It passes the automatic tests, but has not been tried on a physical Intel Mac yet. If something does not work, please [open an issue](https://github.com/Anglersondev/macutils-suite/issues).

## Permissions and privacy

MacUtils Suite asks for a permission only when a tool you installed needs it. Installing such a tool opens the macOS prompt right away and the app notices as soon as you allow it, no restart needed.

| Permission | Used by |
| --- | --- |
| Accessibility | Window tools, switcher, mouse and keyboard tools |
| Input Monitoring | Mouse buttons that are sent as keys |
| Screen Recording | Screenshots, recorder, window previews |
| Full Disk Access | Cleaner and uninstaller |

There is no account, telemetry or tracking. The app checks GitHub for updates, which you can turn off, and connects elsewhere only for features that need it, such as the speed test, online lyrics, Homebrew or a temporary share link. Every connection is listed in [docs/PRIVACY.md](docs/PRIVACY.md), and every permission in [docs/PERMISSIONS.md](docs/PERMISSIONS.md).

## FAQ

**Is it really free?**
Yes. Every tool is free, with no account, ads, subscription or paid tier.

**Which Macs does it run on?**
Macs with Apple silicon (M1 or later) and macOS 14 Sonoma or later. The volume mixer needs macOS 14.4, and Translate from Screen needs macOS 15. There is also a beta for Intel Macs, as a separate download.

**Can it control the fans?**
Yes, on Macs that accept its helper. In Automatic mode the fans speed up as the Mac heats up and reach full speed at 92 °C. You can also set a speed or a curve. All of them need a helper that some Macs block, because the app has no Apple Developer ID. On those Macs, macOS keeps control of the fans.

**Does it free up RAM?**
It helps with what works: it shows the apps holding the most memory, quits or restarts them and measures the result. It has no "clean memory" button, because macOS already manages free memory and those buttons do not make a Mac faster.

**Can I get a Dynamic Island on my Mac?**
Yes. MacUtils Suite adds an optional one around the notch, and it also works on displays without a notch. It shows music, your next event, timers, downloads and system readings.

**Which music players can the Dynamic Island open?**
With nothing playing, it can open YouTube Music, YouTube, Spotify, Deezer, Amazon Music, SoundCloud, TIDAL, Apple Music or another music app on your Mac. You can also choose any other app or paste a custom link to a website. More options are coming soon. Click the player's name in the island to change it.

**Can I watch YouTube in a floating window on my Mac?**
Yes. The Dynamic Island has an optional mini player, installed in Features and fixed to the top of the screen, over your other windows. Resize it, or fold it into a small tab that keeps playing. It opens YouTube, YouTube Music, Instagram, TikTok or a link you paste, and it can show only the video. Some sites ask you to sign in.

**Will it slow down my Mac?**
Tools you do not install are not loaded when the app opens. On one M4 Pro Mac in daily use, version 1.1.1 used about 70 MB of memory in the background, about 170 MB with the Settings window open, and 1% to 4% of one CPU core most of the time. Your numbers depend on the tools you turn on. Screen recording, live window previews and media conversion use more while they run.

**Why does macOS say the app is from an unidentified developer?**
Releases are signed but not notarized by Apple yet. Use **Open Anyway** once in Privacy & Security, or build it yourself from source.

**How do I uninstall it?**
**Settings › Advanced › Uninstall**, or run `./Tools/uninstall.sh`. Both remove the app, its helper and its settings. To keep your settings for later, first turn on the iCloud Drive backup in **Settings › Advanced**. Uninstalling leaves those files alone.

**Something does not work.**
See [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md) or open an issue.

## Build from source

```sh
./Tools/setup-signing.sh   # once: a stable local signature, so macOS keeps your permissions across builds
./build.sh                 # release build in build/stage
./build.sh --install       # build and install into /Applications
./build.sh --test          # run the test suite
./build.sh --intel         # build the Intel app
./Tools/make-dmg.sh        # package the built app as a DMG
```

You need the Xcode Command Line Tools. There are no third-party dependencies.

## Em português

**MacUtils Suite** é um monitor do sistema e gerenciador de janelas gratuito para Mac com Apple silicon. Acompanhe o uso e a temperatura da CPU, a memória, a GPU e a bateria na barra de menus. O app também inclui encaixe de janelas, histórico da área de transferência, captura de tela com OCR, remapeamento de mouse e teclado e controle de volume por app.

- **Instale só o que usar.** Cada recurso é instalado à parte. O que você não instalou não roda, não pede permissão e não gasta memória.
- **Nativo e modular.** Feito em Swift, SwiftUI e AppKit. Os módulos desinstalados ficam sem carregar na abertura, e o monitor coleta as leituras necessárias para os recursos em uso.
- **Privado.** Sem conta, anúncios ou rastreamento. O monitor e o gerenciador de janelas funcionam localmente.
- **Em português**, e em mais 17 idiomas.

**Novidades da 1.1.2**

- **Ventoinhas automáticas:** escolha **Automático** uma vez e elas aceleram conforme o Mac esquenta, até o máximo em 92 °C. O controle das ventoinhas saiu do beta. Se o cartão mostrar **Permitir controle** depois de atualizar, clique nele uma vez.
- **Liberar RAM:** mostra os apps que mais pesam, encerra ou reinicia cada um e mede quanto voltou.
- **Mini player fixo em cima:** recolhe numa abinha sem parar o vídeo e fica do tamanho que você quiser. Agora ele é um item para instalar em **Ajustes › Recursos › Dynamic Island**.
- **Backup no iCloud Drive:** ligue em **Ajustes › Avançado** e suas configurações são salvas sozinhas no seu iCloud Drive. Depois de reinstalar, ou em outro Mac, use **Restaurar do iCloud** no mesmo lugar. Notas do Rascunho e histórico da área de transferência ficam de fora.
- **Barra de comandos:** acha apps pelas iniciais e pesquisa na web.
- **Dynamic Island:** timer com anel e mais minutos, pulo de 15 segundos e avisos de bateria corrigidos.
- **Mais leve:** cerca de 44 MB no disco, contra 101 MB antes. Há também uma versão beta para Macs Intel.

Em **Layout de janelas → Organizar janelas visualmente**, arraste a miniatura para mover a janela ou puxe o canto inferior direito para redimensionar. Em **Prints do Mac turbinados**, ative os prints temporários para copiar e fechar. O botão **Salvar** fica na miniatura e na prévia em tela cheia. Para copiar parte do texto, selecione as palavras na imagem e pressione ⌘C.

Em **Ajustes → Monitor → Temperatura da CPU**, escolha **Média** ou **Mais quente**. O detalhe da CPU mostra as duas leituras.

Em **Mouse e teclado → Remapear teclas**, use **Detectar** para gravar a tecla física e escolher uma ação. No Pebble K380s, o F4 sem Fn pode aparecer como F11. Use **Fechar e testar** para experimentar a regra fora dos Ajustes.

**Site:** [anglersondev.github.io/macutils-suite/](https://anglersondev.github.io/macutils-suite/) (em inglês).

**Como instalar:** baixe o `.dmg` em [Releases](https://github.com/Anglersondev/macutils-suite/releases/latest), arraste para Aplicativos e abra. Na primeira vez, confirme em **Ajustes do Sistema › Privacidade e Segurança › Abrir Mesmo Assim**. Requer macOS 14 ou mais novo e Mac com Apple silicon (M1 ou mais novo). Para Mac Intel, baixe o arquivo que termina em `-intel.DMG` (beta).

## Support development

If MacUtils Suite is useful to you, you can support its development with a voluntary donation. [Donate to Anglerson via PixGG](https://pixgg.com/Anglerson).

International supporters can check the available currencies and payment methods at checkout. PixGG offers international credit card payments. [Payment terms](https://pixgg.com/termos-de-uso).

## Website

The website lives in `docs/` and is written by `./Tools/build-site.py`. Edit the text there, run it and commit the result.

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
