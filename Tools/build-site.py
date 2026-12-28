#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 Anglerson

"""Writes the website in docs/ (GitHub Pages serves that folder from main).

Run ./Tools/build-site.py after changing the text below, the version or the
tool list, then commit docs/. It has no dependencies and makes no requests.
"""
from datetime import date
from html import escape
from pathlib import Path
import json
import plistlib
import re

ROOT = Path(__file__).resolve().parents[1]
DOCS = ROOT / "docs"
SITE = "https://anglersondev.github.io/macutils-suite/"
REPO = "https://github.com/Anglersondev/macutils-suite"
VERSION = plistlib.loads((ROOT / "Resources/Info.plist").read_bytes())["CFBundleShortVersionString"]
DMG = f"{REPO}/releases/download/v{VERSION}/MacUtilsSuite-{VERSION}.dmg"
INTEL = f"{REPO}/releases/download/v{VERSION}/MacUtilsSuite-{VERSION}-intel.DMG"
RELEASED = "2026-12-28"  # last time the release files changed
UPDATED = date.today().isoformat()
INDEXNOW = "bf22ed962b12fc74eed723d0e31bc0a1"

# Every tool in FeatureCatalog.swift, in its order. main() checks the count.
GROUPS = [
    ("windows", "Windows and Dock", "Switch, snap and tidy windows without leaving the keyboard or the Dock.", "windowsDock", [
        ("Window switcher", "Switch between apps and single windows with live previews, in the style of Alt-Tab."),
        ("Dock Preview", "Hover a Dock icon to see its open windows and pick one."),
        ("Dock clicks", "Click a Dock icon to minimize the app or cycle through its windows."),
        ("Maximize windows", "The green button fills the desktop instead of entering full screen."),
        ("Window layout", "Snap windows with shortcuts, screen edges or gestures, and move them in a visual organizer."),
        ("Quit on close", "Quit an app when you close its last window."),
        ("Keep Spaces in a fixed order", "Stops macOS from reordering your desktops by recent use."),
        ("Hide menu bar icons", "Tuck the menu bar icons you rarely use behind an arrow."),
        ("Menu bar controls", "Give Keep awake, microphone, Night Shift, volume or brightness an icon of its own."),
        ("Window Grid", "Shows every open window as an equal tile, grouped by app."),
    ]),
    ("input", "Mouse and keyboard", "Make any mouse, trackpad or keyboard behave the way you expect.", "mouseKeyboard", [
        ("Invert mouse scrolling", "Reverse the wheel and leave the trackpad direction alone."),
        ("Scroll sideways while holding a key", "Hold a key to turn vertical wheel steps into horizontal scrolling."),
        ("Zoom", "Hold a key and scroll to zoom, like a trackpad pinch."),
        ("Focus follows mouse", "Focus the window under the pointer."),
        ("Smooth scrolling", "Adds smooth motion to a stepped mouse wheel."),
        ("Linear scrolling", "Each wheel step moves the same distance at any speed."),
        ("Scroll faster while holding a key", "Hold a key to multiply the scroll distance."),
        ("Disable mouse acceleration", "Moves the pointer by the same amount however fast you move the mouse, at any speed from 0.1× to 10×."),
        ("Side buttons", "Use the side buttons for Back and Forward."),
        ("Mouse button shortcuts", "Assign shortcuts, system actions, apps or websites to extra buttons and side wheels."),
        ("Trackpad middle click", "Click with three fingers for a middle click."),
        ("Extra click filter", "Ignores the double clicks a worn mouse switch adds."),
        ("Debounce", "Ignores accidental repeated key presses."),
        ("Text snippets", "Type a short trigger to insert a longer text."),
        ("Super key", "Turn Caps Lock or a right modifier into a hyper key."),
        ("Key remapping", "Map a key to another key, a shortcut or an action such as Mission Control."),
        ("Quit & close protection", "Protects against pressing Command-Q or Command-W by accident."),
    ]),
    ("files", "Clipboard and files", "Keep what you copy, and give Finder the commands it is missing.", "clipboardFiles", [
        ("Clipboard", "Searchable clipboard history, kept on your Mac."),
        ("Paste as plain text", "Paste without the original formatting."),
        ("Cut & paste", "Move files in Finder with Command-X and Command-V."),
        ("Rename shortcut", "Rename the selected file with a key you choose."),
        ("New File", "Create a document from the Finder right-click menu."),
        ("Finder your way", "Set the size of new windows, the default view, folders first, hidden files and more."),
        ("Shelf", "Hold files at the menu bar while you move between apps."),
        ("Clean URL", "Removes tracking parameters from the links you copy."),
        ("Disk image installer", "Installs the app inside a DMG and cleans up after it."),
    ]),
    ("sound", "Sound", "Set the volume of each app and choose where sound goes.", "sound", [
        ("Volume mixer", "A volume slider for each app (macOS 14.4 or later)."),
        ("Output switcher", "Cycle through speakers and headphones with a shortcut."),
        ("Audio device priority", "Uses your preferred input and output when they connect."),
        ("Mute microphone", "Mute the microphone from any app."),
        ("Music app blocker", "Stops media keys from opening Music."),
    ]),
    ("energy", "Energy and display", "Control sleep, brightness and resolution from one place.", "energyDisplay", [
        ("Keep awake", "Keeps the Mac on for a set time, until a time of day or while chosen apps run."),
        ("Displays", "Adjust the brightness of supported external monitors and turn displays on or off."),
        ("Extra brightness", "Raises XDR displays above the normal maximum."),
        ("Bluetooth on sleep", "Turns Bluetooth off while the Mac sleeps."),
        ("Night Shift", "Turn Night Shift on or off and adjust its warmth."),
        ("Screen resolution", "Lists the HiDPI modes that System Settings hides, with a 15 second trial."),
    ]),
    ("tools", "Screenshots and everyday tools", "Capture, clean, launch and look things up.", "tools", [
        ("Quick panel", "A floating panel with your favorite tools."),
        ("Quick toggles", "One-click actions such as dark mode and emptying the Trash."),
        ("Quit apps", "Quit open apps one by one, all at once or all except the one in front."),
        ("Color picker", "Copy the color of any point on the screen."),
        ("Copy text from screen", "Recognizes text (OCR) and QR codes in any area of the screen, on the Mac."),
        ("Cleaning Mode", "Locks the keyboard and screen while you wipe them."),
        ("Media", "Compress videos, images and GIFs."),
        ("Cleaner", "Finds caches and junk files to remove."),
        ("Uninstaller", "Removes an app together with its leftovers."),
        ("Homebrew", "Search, install and update Homebrew packages."),
        ("App updates", "Finds updates for the apps you have installed."),
        ("Screenshot", "Capture an area, a window or a scrolling page, then annotate it."),
        ("Mac screenshots, supercharged", "Adds copy, edit, pin and OCR to the screenshots macOS already takes."),
        ("Camera preview", "A floating mirror that uses your camera."),
        ("Radial menu", "A wheel of favorite actions around the pointer."),
        ("Scratchpad", "Floating notes for things you need only for a while."),
        ("Command Bar", "One search field that finds apps by name or initials, files and actions, and can search the web."),
        ("Screen recording", "Record an area, a window or the screen, then trim it or export a GIF."),
        ("Wallpaper", "Change the wallpaper without opening System Settings."),
        ("Kill Process", "Find a running process and stop or restart it."),
        ("Port Manager", "Shows which process is listening on each port."),
        ("Free Up RAM", "Shows the apps using the most memory, quits or restarts them and measures what came back."),
        ("Modes", "Open and quit apps, hide the rest and restore a window layout in one click."),
        ("Presentation Mode", "Hides desktop icons, the Dock and other apps before you share the screen."),
        ("Translate from Screen", "Translates the text in any area of the screen, on the Mac (macOS 15 or later)."),
        ("Floating Window", "Keeps a live copy of part of any window above the others."),
        ("Shortcut Cheat Sheet", "Hold Command to see the shortcuts of the app in front."),
        ("Screen Ruler", "Measures width, height and distance in points or pixels."),
        ("Breaks", "Quiet break reminders and a Pomodoro timer."),
    ]),
    ("dynamic-island", "Dynamic Island for the notch", "An optional island around the camera for music, timers, files and alerts.", "dynamicIsland", [
        ("Dynamic Island", "Music, controls and everyday tools at the top of the screen. Opens YouTube Music, YouTube, Spotify, Deezer, Amazon Music, SoundCloud, TIDAL, Apple Music, another app or a custom link."),
        ("Calendar", "The month and your next appointments."),
        ("Notifications", "Shows new system notifications in the island."),
        ("Dynamic Island Gestures", "Scroll to open or close it, and swipe to change the song or page."),
        ("Timer", "Timers, a stopwatch and focus sessions."),
        ("Accessory alerts", "Shows connected accessories and warns when a battery reaches 20%."),
        ("Lyrics", "Follow the lyrics of the current song."),
        ("Up next", "Shows the songs waiting in the player's queue."),
        ("Bars follow the music", "Equalizer bars that move with the sound (macOS 14.4 or later)."),
        ("Downloads", "Shows files arriving in a folder you choose."),
        ("AI Agents", "Usage limits and running work for Claude, Codex, OpenCode, GitHub Copilot and Cursor."),
        ("Watch", "Turns part of a window into a live activity and tells you when it changes."),
        ("Companion", "A small character that reacts to what happens on your Mac."),
        ("Mini player", "Keeps a YouTube, Instagram, TikTok or other web video fixed at the top of the screen. Any size, and it folds into a tab."),
    ]),
    ("monitor", "System monitor", "Readings in the menu bar, with history graphs and alerts one click away.", "monitor", [
        ("CPU", "Processor use, average and hottest temperature, and the processes behind them."),
        ("GPU", "Graphics use and temperature."),
        ("Memory", "Memory in use, app memory and pressure."),
        ("Network", "Download and upload speed, with an optional speed test."),
        ("Disks", "Free space and disk activity."),
        ("Power", "Battery level, health, power draw and charging."),
        ("Connected Devices", "External USB devices, and the battery of your mouse, keyboard and headphones."),
        ("Fan Control", "Fan speed readings, plus an Automatic mode and curves on Macs that accept the helper."),
    ]),
]

FAQ = [
    ("What is MacUtils Suite?",
     "MacUtils Suite is a free, open-source Mac app that puts 98 optional tools in the menu bar. It covers system monitoring, window management, mouse and keyboard settings, clipboard history, screenshots with text recognition, volume per app, Finder extras and a Dynamic Island for the notch. You install only the tools you want."),
    ("Is MacUtils Suite free?",
     "Yes. Every tool is free, with no account, subscription, ads or paid tier. The source code is on GitHub under the GPL-3.0-or-later license. Donations are optional."),
    ("Which Macs does it support?",
     "Any Mac with Apple silicon (M1 or later) running macOS 14 Sonoma or later. There is also a beta for Intel Macs, as a separate download that has not been tested on a physical Intel Mac yet. The volume mixer needs macOS 14.4, and Translate from Screen needs macOS 15."),
    ("Why does macOS block the app the first time?",
     "The app is signed, but Apple has not notarized it. After the first attempt to open it, go to System Settings, Privacy & Security, and click Open Anyway. You do this once."),
    ("Will 98 tools slow down my Mac?",
     "Tools you do not install are not loaded when the app opens. On one M4 Pro Mac in daily use, version 1.1.1 used about 70 MB of memory in the background, about 170 MB with the Settings window open, and 1% to 4% of one CPU core most of the time. Your numbers depend on the tools you turn on."),
    ("Does it free up RAM?",
     "It helps with what works. Free Up RAM shows the apps holding the most memory, quits or restarts them and measures how much came back. It has no clean memory button, because macOS already manages free memory and those buttons do not make a Mac faster."),
    ("Can I get a Dynamic Island on my Mac?",
     "Yes. MacUtils Suite adds an optional Dynamic Island around the notch, and it also works on displays without one. It shows music, your next event, timers, downloads and system readings. With nothing playing, it opens the music app or website you choose, such as YouTube Music, Spotify or Apple Music. Click the player's name in the island to change it."),
    ("Which music players can the Dynamic Island open?",
     "With nothing playing, it can open YouTube Music, YouTube, Spotify, Deezer, Amazon Music, SoundCloud, TIDAL, Apple Music or another music app on your Mac. You can also choose any other app or paste a custom link to a website. More options are coming soon. Click the player's name in the island to change it."),
    ("Can I watch YouTube in a floating window on my Mac?",
     "Yes. The Dynamic Island has an optional mini player fixed to the top of the screen, over your other windows. Resize it freely or fold it into a small tab that keeps playing. It opens YouTube, YouTube Music, Instagram, TikTok or a link you paste, and it can show only the video. Some sites ask you to sign in. Install it in Settings, Features, Dynamic Island."),
    ("Does it collect my data?",
     "No. There is no telemetry, analytics or tracking. The app checks GitHub for updates, which you can turn off, and connects elsewhere only for features that need it, such as the speed test, lyrics or Homebrew. The privacy page lists every connection."),
    ("Can it control the fans?",
     "Yes, on Macs that accept its helper. In Automatic mode the fans speed up as the Mac heats up and reach full speed at 92 °C. You can also set a speed or a temperature curve. All of them need a helper that some Macs block, because the app is not signed with an Apple Developer ID. On those Macs, macOS keeps control of the fans. If the Fan Control card shows Allow control, for example after an update, click it once."),
    ("Can I back up my settings?",
     "Yes. In Settings, Advanced, you can turn on automatic backup to your own iCloud Drive, then choose Restore from iCloud after reinstalling or on another Mac. You can also export the settings to a file. Scratchpad notes and clipboard history are never included."),
    ("How do I uninstall it?",
     "Open Settings, Advanced, Uninstall. That removes the app, its helper and its settings, and puts back the macOS preferences it changed."),
]

# The main news of this version, for llms.txt. CHANGELOG.md has the full list.
NEWS = [
    "Fan Control has an Automatic mode that speeds the fans up as the Mac heats up, and is no longer a beta",
    "Free Up RAM shows the apps using the most memory, quits or restarts them and measures what came back",
    "The mini player is fixed to the top of the screen, takes any size and folds into a tab that keeps playing",
    "Settings can back themselves up to the user's own iCloud Drive",
    "The pointer speed can be chosen from 0.1× to 10× while mouse acceleration is off",
    "The app takes about 44 MB on disk, down from about 101 MB",
    "First version for Intel Macs, as a separate beta download",
]

COMPARE = [
    ("Menu bar system monitor", "Stats, iStat Menus", "CPU, GPU, memory, network, disk and battery readings, temperatures, graphs and alerts.",
     "You need years of history."),
    ("Window snapping", "Rectangle, Magnet", "Shortcuts, edge snapping, gestures, a visual organizer and saved layouts.",
     "You only want snapping and nothing else."),
    ("App and window switcher", "AltTab", "Live previews of every window, including other desktops.",
     "You rely on its detailed appearance options."),
    ("Mouse settings", "Mos, LinearMouse, SteerMouse", "Reverse and smooth scrolling, acceleration off with a pointer speed of your choice, actions for extra buttons.",
     "You need a separate profile for each mouse."),
    ("Clipboard history", "Maccy, Paste", "Local history with search and paste as plain text.",
     "You want your clipboard synced between devices."),
    ("Keep awake", "Amphetamine, Caffeine", "Timers, schedules, and triggers for power, displays and apps.",
     "You use complex trigger combinations."),
    ("Monitor brightness", "MonitorControl", "Brightness of supported external monitors, plus extra brightness on XDR displays.",
     "Your monitor works better with it."),
    ("Volume per app", "SoundSource, Background Music", "A slider for each app and an output switcher.",
     "You need audio effects or per-app equalizers."),
    ("Screenshots and OCR", "CleanShot X, TextSniper", "Area, window and scrolling capture, annotation, recording and OCR.",
     "You need cloud links for a team."),
    ("Uninstaller", "AppCleaner", "Removes an app and its leftovers, and cleans caches.",
     "You uninstall an app only now and then."),
    ("Notch island", "NotchNook", "Music, lyrics, calendar, timers, a file shelf and downloads.",
     "You want only a notch app."),
]

CSS = """
:root{color-scheme:light dark;--bg:light-dark(#fff,#0e1420);--ink:light-dark(#121826,#eef2fa);--soft:light-dark(#4a5468,#aab6cc);--line:light-dark(#d8dfec,#2a3448);--tint:light-dark(#e9f0ff,#16203a);--blue:light-dark(#1d5bd6,#8db4ff);--field:#1b57cf;--deep:#123f9e;--sun:#ffd34d}
*{box-sizing:border-box;min-width:0}
html{scroll-behavior:smooth;scroll-padding-top:72px;-webkit-text-size-adjust:100%}
body{margin:0;background:var(--bg);color:var(--ink);font:17px/1.6 -apple-system,BlinkMacSystemFont,"SF Pro Text","Segoe UI",Roboto,sans-serif;overflow-x:clip}
img{display:block;max-width:100%;height:auto}
a{color:var(--blue);text-underline-offset:3px}
a:focus-visible,button:focus-visible,input:focus-visible,summary:focus-visible{outline:3px solid var(--sun);outline-offset:3px;border-radius:6px}
h1,h2,h3{font-family:-apple-system,BlinkMacSystemFont,"SF Pro Display","Segoe UI",Roboto,sans-serif;line-height:1.1;letter-spacing:-.015em;text-wrap:balance;margin:0}
h1{font-size:clamp(34px,5vw,54px);font-weight:750}h2{font-size:clamp(28px,3.4vw,40px);font-weight:720}h3{font-size:20px;line-height:1.3}
p{margin:0}ul,ol{margin:0;padding:0}
.band{padding-block:clamp(44px,6vw,88px);padding-inline:max(5vw,18px)}
.in{max-width:1180px;margin-inline:auto}
.skip{position:absolute;left:-999px}.skip:focus{left:12px;top:12px;background:#fff;color:#000;padding:10px 14px;z-index:9}
.top{background:var(--field);color:#fff;padding:10px max(5vw,18px)}
.top .in{display:flex;align-items:center;gap:6px 22px;flex-wrap:wrap}
.top a{color:#fff;text-decoration:none;display:inline-flex;align-items:center;min-height:44px}.top a:hover,.top a[aria-current]{text-decoration:underline}
.brand{font-weight:700;gap:10px;margin-right:auto}
.hero{background:linear-gradient(180deg,#0f3a9c,#1b57cf 55%,#2f74ec);color:#fff;padding-top:clamp(32px,4vw,60px);padding-bottom:clamp(36px,5vw,72px)}
.hero .copy{max-width:47em;margin-inline:auto;text-align:center}
.hero h1{font-size:clamp(36px,5.6vw,64px)}
.hero p{font-size:clamp(18px,1.7vw,20px);margin:18px auto 0;max-width:38em}
.hero .cta{justify-content:center}
.cover{width:100%;margin-top:clamp(28px,4vw,52px);border-radius:clamp(10px,1.6vw,22px);box-shadow:0 30px 80px #04123d8c,0 0 0 1px #ffffff2e}
.cta{display:flex;flex-wrap:wrap;gap:12px;margin-top:28px}
.btn{display:inline-flex;align-items:center;min-height:50px;padding:0 24px;border-radius:12px;font-weight:650;text-decoration:none;background:var(--sun);color:#17233f}
.btn.alt{background:transparent;color:#fff;box-shadow:inset 0 0 0 2px #ffffff8c}.btn:hover{filter:brightness(1.06)}
.hero small{display:block;margin-top:16px;font-size:15px;color:#dfe9ff}
.page{background:var(--field);color:#fff}.page p{font-size:19px;margin-top:16px;max-width:42em}
.page a:not(.btn){color:#fff}
.crumb{font-size:15px;margin-bottom:14px}
.lead{font-size:19px;color:var(--soft);margin-top:14px;max-width:44em}
.tint{background:var(--tint)}
.groups{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:0 clamp(24px,5vw,72px);margin-top:28px;list-style:none}
.groups li{border-top:1px solid var(--line);padding:20px 0}
.groups h3{display:flex;justify-content:space-between;gap:12px}.groups h3 span{color:var(--soft);font-weight:500;font-size:16px;white-space:nowrap}
.groups p{color:var(--soft);margin-top:6px}
.show{display:grid;grid-template-columns:minmax(0,1.35fr) minmax(0,1fr);gap:clamp(24px,5vw,72px);align-items:center}
.show+.show{margin-top:clamp(48px,7vw,104px)}.show.flip>:first-child{order:2}
.show img{width:100%;border-radius:clamp(8px,1.2vw,14px);filter:drop-shadow(0 16px 34px light-dark(#1b2f6633,#0007))}
.pic{display:block;width:100%;max-width:820px;margin-top:28px;filter:drop-shadow(0 16px 34px light-dark(#1b2f6633,#0007))}
.show p{color:var(--soft);margin-top:14px}.show ul{margin-top:16px;padding-left:1.2em;color:var(--soft)}.show li{margin-top:6px}
.wrap{overflow-x:auto;margin-top:28px}
table{border-collapse:collapse;width:100%;font-size:16px}
th,td{text-align:left;vertical-align:top;padding:14px 18px 14px 0;border-top:1px solid var(--line)}thead th{border:0;color:var(--soft);font-weight:600}tbody th{font-weight:650}
details{border-top:1px solid var(--line)}details:last-of-type{border-bottom:1px solid var(--line)}
summary{cursor:pointer;font-weight:650;font-size:18px;padding:16px 0;min-height:44px}details p{color:var(--soft);padding-bottom:20px;max-width:46em}
.faq{margin-top:24px}
.steps{padding-left:0;list-style:none;margin-top:26px;counter-reset:s;display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:26px}
.steps li{counter-increment:s;border-top:4px solid var(--blue);padding-top:14px}.steps li::before{content:counter(s) ". ";font-weight:700}
.end{background:var(--deep);color:#fff}.end p{margin-top:14px;font-size:19px}
.tools{margin-top:26px;list-style:none;display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:0 clamp(24px,5vw,72px)}
.tools li{border-top:1px solid var(--line);padding:14px 0}.tools b{display:block}.tools span{color:var(--soft)}
.filter{display:block;margin-top:24px;font-weight:600}.filter input{display:block;width:100%;max-width:460px;min-height:50px;margin-top:8px;padding:0 16px;font:inherit;border:0;border-radius:12px;background:#fff;color:#121826}
#none{font-size:19px}[hidden]{display:none!important}
.jump{display:flex;gap:10px 20px;flex-wrap:wrap;margin-top:22px}.jump a{min-height:32px}
section[id]{scroll-margin-top:12px}
.prose h2{margin-top:48px}.prose h2:first-child{margin-top:0}.prose>p,.prose>ul,.prose>ol{margin-top:14px;max-width:44em}.prose>ul,.prose>ol{padding-left:1.3em}.prose li{margin-top:8px}
code{font:.92em ui-monospace,SFMono-Regular,Menlo,monospace;background:var(--tint);padding:2px 6px;border-radius:6px;overflow-wrap:anywhere}
footer{font-size:15px;color:var(--soft);padding:36px max(5vw,18px)}footer .in{display:grid;gap:12px}footer nav{display:flex;flex-wrap:wrap;gap:8px 20px}
@media(max-width:860px){.show{grid-template-columns:minmax(0,1fr)}.show.flip>:first-child{order:0}.steps{grid-template-columns:repeat(2,minmax(0,1fr))}}
@media(max-width:640px){.groups,.tools,.steps{grid-template-columns:minmax(0,1fr)}.btn{flex:1 1 100%;justify-content:center}.brand{flex:1 1 100%}.top a:not(.brand){font-size:16px}
.stack thead{position:absolute;left:-9999px}.stack tr{display:block;padding:14px 0;border-top:1px solid var(--line)}.stack th,.stack td{display:block;border:0;padding:3px 0}.stack td::before{content:attr(data-l) ": ";color:var(--soft);font-weight:600}}
@media(prefers-reduced-motion:reduce){html{scroll-behavior:auto}}
"""

AUTHOR = {"@type": "Person", "@id": SITE + "#author", "name": "Anglerson", "url": "https://github.com/Anglersondev"}


def img(name, alt, width, height, *, sizes="(max-width:860px) 92vw, 640px", eager=False, cls="", base=""):
    load = 'fetchpriority="high"' if eager else 'loading="lazy" decoding="async"'
    c = f' class="{cls}"' if cls else ""
    return (f'<img{c} src="{base}assets/{name}-800.webp" srcset="{base}assets/{name}-800.webp 800w, '
            f'{base}assets/{name}.webp {width}w" sizes="{sizes}" width="{width}" height="{height}" alt="{escape(alt)}" {load}>')


def page(path, title, description, body, schema, *, script=""):
    base = "../" * path.count("/")
    url = SITE + path
    if len(title) > 65 or not 110 <= len(description) <= 160:
        raise SystemExit(f"{path or 'home'}: title {len(title)}, description {len(description)} characters")
    links = [("features/", "Features"), ("compare/", "Compare"), ("install/", "Install"), (REPO, "GitHub")]
    nav = "".join(f'<a href="{h if h.startswith("http") else base + h}"{" aria-current=page" if h == path else ""}>{t}</a>'
                  for h, t in links)
    graph = json.dumps({"@context": "https://schema.org", "@graph": schema}, ensure_ascii=False,
                       separators=(",", ":")).replace("</", "<\\/")
    html = f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>{escape(title)}</title>
<meta name="description" content="{escape(description)}">
<link rel="canonical" href="{url}">
<meta name="robots" content="index,follow,max-snippet:-1,max-image-preview:large,max-video-preview:-1">
<meta name="author" content="Anglerson">
<meta name="theme-color" content="#1b57cf">
<meta property="og:type" content="website">
<meta property="og:site_name" content="MacUtils Suite">
<meta property="og:title" content="{escape(title)}">
<meta property="og:description" content="{escape(description)}">
<meta property="og:url" content="{url}">
<meta property="og:locale" content="en_US">
<meta property="og:image" content="{SITE}assets/og.jpg">
<meta property="og:image:width" content="1200">
<meta property="og:image:height" content="630">
<meta property="og:image:alt" content="MacUtils Suite, a free system monitor and window manager for Mac">
<meta name="twitter:card" content="summary_large_image">
<link rel="icon" href="{base}assets/favicon.png" type="image/png" sizes="48x48">
<link rel="apple-touch-icon" href="{base}assets/apple-touch-icon.png">
<link rel="sitemap" type="application/xml" href="{base}sitemap.xml">
<link rel="alternate" type="text/plain" title="Summary for AI assistants" href="{base}llms.txt">
<style>{CSS.strip()}</style>
<script type="application/ld+json">{graph}</script>
</head>
<body>
<a class="skip" href="#main">Skip to content</a>
<header class="top"><div class="in"><a class="brand" href="{base or './'}"><img src="{base}assets/icon.webp" width="32" height="32" alt="">MacUtils Suite</a><nav aria-label="Main" style="display:contents">{nav}</nav></div></header>
<main id="main">
{body.strip()}
</main>
<footer><div class="in"><nav aria-label="Footer"><a href="{base}features/">All 98 tools</a><a href="{base}compare/">Compare</a><a href="{base}install/">Install and uninstall</a><a href="{REPO}/blob/main/docs/PRIVACY.md">Privacy</a><a href="{REPO}/blob/main/docs/PERMISSIONS.md">Permissions</a><a href="{REPO}/blob/main/CHANGELOG.md">Changelog</a><a href="{REPO}/issues">Report a problem</a><a href="https://pixgg.com/Anglerson">Donate</a></nav>
<p>MacUtils Suite {VERSION} is free software by Anglerson under the GPL-3.0-or-later license. It is based on <a href="https://github.com/vorssaint/vorssaint-utils">Vorssaint Utils</a>, with parts from <a href="{REPO}/blob/main/THIRD_PARTY_NOTICES.md">other open-source projects</a>.</p>
<p>Mac and macOS are trademarks of Apple Inc. This project is not affiliated with Apple or with the other apps named here.</p></div></footer>{script}
</body>
</html>
"""
    target = DOCS / path / "index.html"
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(html)


def crumbs(path, name):
    return {"@type": "BreadcrumbList", "itemListElement": [
        {"@type": "ListItem", "position": 1, "name": "MacUtils Suite", "item": SITE},
        {"@type": "ListItem", "position": 2, "name": name, "item": SITE + path}]}


def web(path, title, description, kind="WebPage", **extra):
    return {"@type": kind, "@id": SITE + path + "#page", "url": SITE + path, "name": title, "description": description,
            "inLanguage": "en", "isPartOf": {"@id": SITE + "#site"}, "about": {"@id": SITE + "#app"},
            "dateModified": UPDATED, **extra}


APP = {
    "@type": "SoftwareApplication", "@id": SITE + "#app", "name": "MacUtils Suite", "url": SITE,
    "description": "Free, open-source Mac app with 98 optional tools for system monitoring, window management, mouse and keyboard settings, clipboard history, screenshots, sound and Finder.",
    "applicationCategory": "UtilitiesApplication", "applicationSubCategory": "System monitor and window manager",
    "operatingSystem": "macOS 14 or later", "processorRequirements": "Apple silicon (M1 or later)",
    "softwareVersion": VERSION, "datePublished": "2026-12-10", "dateModified": RELEASED, "fileSize": "22 MB", "downloadUrl": DMG, "installUrl": SITE + "install/",
    "releaseNotes": f"{REPO}/releases/tag/v{VERSION}", "license": "https://www.gnu.org/licenses/gpl-3.0.html",
    "isAccessibleForFree": True, "offers": {"@type": "Offer", "price": "0", "priceCurrency": "USD"},
    "author": {"@id": SITE + "#author"}, "publisher": {"@id": SITE + "#author"}, "image": SITE + "assets/og.jpg",
    "screenshot": [SITE + f"assets/{n}.webp" for n in ("hero", "menu-bar-system-monitor", "free-up-ram", "window-switcher", "dynamic-island", "mini-player", "key-remapping", "features")],
    "featureList": [g[1] for g in GROUPS], "sameAs": [REPO],
}


def home():
    title = "MacUtils Suite: Free System Monitor & Window Manager for Mac"
    desc = "Free, open-source Mac app with 98 optional tools: system monitor, window manager, clipboard history, key remapping and screenshots. macOS 14 or later."
    groups = "".join(f'<li><h3><a href="features/#{i}">{escape(n)}</a><span>{len(t)} tools</span></h3><p>{escape(d)}</p></li>'
                     for i, n, d, _, t in GROUPS)
    faq = "".join(f"<details><summary>{escape(q)}</summary><p>{escape(a)}</p></details>" for q, a in FAQ)
    body = f"""
<section class="band hero"><div class="in"><div class="copy">
<h1>98 free Mac tools in one menu bar app</h1>
<p>MacUtils Suite is a system monitor, a window manager and a Dynamic Island for your Mac, with tools for the keyboard, mouse, clipboard, sound and screenshots. Install only the ones you want.</p>
<div class="cta"><a class="btn" href="{DMG}">Download for Mac</a><a class="btn alt" href="features/">See all 98 tools</a></div>
<small>Free and open source. Version {VERSION}, for Apple silicon and macOS 14 or later. No account, no ads.</small></div>
<img class="cover" src="assets/hero-800.webp" srcset="assets/hero-800.webp 800w, assets/hero-1400.webp 1400w, assets/hero.webp 2400w" sizes="(max-width:1240px) 92vw, 1160px" width="2400" height="1420" alt="MacUtils Suite on a Mac: the Monitor settings, the menu bar panel with CPU and GPU temperatures, and the Dynamic Island playing music" fetchpriority="high"></div></section>

<section class="band"><div class="in"><h2>What you can do with it</h2>
<p class="lead">Each tool installs on its own inside the app. The ones you leave out do not load, ask for permission or appear in the menus.</p>
<ul class="groups">{groups}</ul></div></section>

<section class="band tint"><div class="in">
<div class="show">{img("menu-bar-system-monitor", "MacUtils Suite menu bar panel in light and dark mode, with CPU and GPU temperature, usage graphs and memory pressure", 1600, 1480)}
<div><h2>See what your Mac is doing</h2><p>Keep CPU, memory, temperatures and network speed in the menu bar. Click for graphs, memory pressure and the apps behind the numbers.</p>
<ul><li>Choose and order the readings you want</li><li>Average and hottest CPU temperature</li><li>Alerts for high load, heat and low battery</li><li>Fans that speed up by themselves as the Mac heats up, on Macs that accept the helper</li></ul></div></div>
<div class="show flip">{img("free-up-ram", "Free Up RAM with the memory pressure, a plain answer on whether the Mac needs memory, and the apps using the most RAM", 1600, 1160)}
<div><h2>Free up RAM without the placebo</h2><p>See if your Mac needs memory at all, and which apps hold the most. Quit or restart them, then read how much came back.</p>
<ul><li>A plain answer before you close anything</li><li>Each app counted together with its helper processes</li><li>What helps and what does not, explained</li></ul></div></div>
<div class="show">{img("window-switcher", "Window switcher settings with three layouts: window previews, large icons and a simple list", 1600, 1160)}
<div><h2>Put every window where you want it</h2><p>Switch between windows with live previews. Snap them with a shortcut or by dragging to a screen edge, then save the layout and bring it back later.</p>
<ul><li>Halves, thirds, quarters, grids and columns</li><li>Window previews in the Dock</li><li>A green button that maximizes</li></ul></div></div>
<div class="show flip">{img("dynamic-island", "Four sections of the Dynamic Island on a Mac: now playing, controls, system readings and a timer", 2080, 1200)}
<div><h2>Put the notch to work</h2><p>The optional Dynamic Island shows music, your next event, timers, downloads and system readings. It also works on displays without a notch.</p>
<ul><li>With nothing playing, it opens YouTube Music, YouTube, Spotify, Deezer, Amazon Music, SoundCloud, TIDAL or Apple Music</li><li>Or choose another app or a custom link, with more options coming soon</li><li>An optional mini player keeps a YouTube, Instagram or TikTok video at the top, over your other windows</li><li>Lyrics and the songs that come next</li><li>A shelf for files you are moving</li></ul></div></div>
<div class="show">{img("mini-player", "The mini player open under the menu bar, and folded into a small tab that keeps playing", 2080, 1000)}
<div><h2>Keep a video at the top of the screen</h2><p>The optional mini player stays over your other windows. Drag its edges to any size, slide it along the top, or fold it into a small tab that keeps playing.</p>
<ul><li>YouTube, YouTube Music, Instagram, TikTok or a link you paste</li><li>Show the whole page or only the video</li><li>Installs on its own, inside Dynamic Island</li></ul></div></div>
<div class="show flip">{img("key-remapping", "Key remapping with an on-screen keyboard and rules that show the desktop and open Mission Control", 1600, 1160)}
<div><h2>Give keys and buttons a new job</h2><p>Record a key, then pick another key, a shortcut or an action such as Mission Control. Extra mouse buttons and side wheels work the same way.</p>
<ul><li>Reverse the mouse wheel and keep the trackpad as it is</li><li>Turn off mouse acceleration and still choose the pointer speed</li><li>Use Caps Lock as a hyper key</li></ul></div></div>
<div class="show">{img("radial-menu-command-bar", "The radial menu with media, screenshot and folder actions, next to the command bar converting 100 km to miles", 2080, 1000)}
<div><h2>Reach any action in a second</h2><p>Open a wheel of your favorite actions around the pointer, or type in the command bar to find apps, convert units and do the math.</p></div></div>
<div class="show flip">{img("features-dark", "Features page in dark mode, with 91 of 98 tools installed and three ready-made bundles", 1600, 1160)}
<div><h2>Keep it as small as you like</h2><p>Start with a bundle or pick tools one by one. A tool you remove leaves the menus and settings, and is not loaded the next time the app opens.</p></div></div>
</div></section>

<section class="band"><div class="in"><h2>Install it in four steps</h2>
<ol class="steps"><li><a href="{DMG}">Download the DMG</a> and open it.</li><li>Drag MacUtils Suite to Applications.</li><li>Open it. If macOS blocks it, choose Open Anyway in Privacy &amp; Security.</li><li>Pick a bundle, or choose tools one by one.</li></ol>
<p class="lead">The app is signed but not notarized by Apple, so macOS asks you to confirm once. <a href="install/">Read the full install guide</a>.</p></div></section>

<section class="band tint"><div class="in"><h2>Questions and answers</h2><div class="faq">{faq}</div></div></section>

<section class="band end"><div class="in"><h2>Try it with the tools you need today</h2><p>You can add the rest later, or remove any of them in one click.</p>
<div class="cta"><a class="btn" href="{DMG}">Download MacUtils Suite {VERSION}</a><a class="btn alt" href="{REPO}">View the source code</a></div></div></section>
"""
    page("", title, desc, body, [
        {"@type": "WebSite", "@id": SITE + "#site", "url": SITE, "name": "MacUtils Suite", "inLanguage": "en", "publisher": {"@id": SITE + "#author"}},
        AUTHOR, APP, web("", title, desc, primaryImageOfPage=SITE + "assets/og.jpg"),
        {"@type": "FAQPage", "@id": SITE + "#faq", "mainEntity": [
            {"@type": "Question", "name": q, "acceptedAnswer": {"@type": "Answer", "text": a}} for q, a in FAQ]}])


def picture(group):
    if group not in PICTURES:
        return ""
    name, alt, width, height = PICTURES[group]
    return img(name, alt, width, height, sizes="(max-width:900px) 92vw, 820px", cls="pic", base="../")


PICTURES = {  # group: (file, description, width, height)
    "windows": ("window-layout", "Window layout settings with the window organizer and the window grid", 1600, 1160),
    "input": ("mouse-settings", "Mouse and trackpad settings with tracking speed, acceleration and extra buttons", 1600, 1160),
    "dynamic-island": ("dynamic-island-settings", "Dynamic Island settings with a preview of the player, and YouTube Music chosen to open when nothing is playing", 1600, 1303),
    "tools": ("free-up-ram", "Free Up RAM with the memory pressure and the apps using the most RAM", 1600, 1160),
    "monitor": ("monitor-settings", "Monitor settings with CPU, temperature, memory and network in the menu bar", 1600, 1160),
}


def features():
    title = "All 98 Mac Tools in MacUtils Suite: Full Feature List"
    desc = "The full list of 98 free Mac tools in MacUtils Suite: window snapping, system monitor, mouse and keyboard, clipboard, OCR, sound, Finder and the notch."
    jump = "".join(f'<a href="#{i}">{escape(n)}</a>' for i, n, *_ in GROUPS)
    sections = "".join(
        f'<section class="band{" tint" if k % 2 else ""}" id="{i}"><div class="in"><h2>{escape(n)}</h2><p class="lead">{escape(d)}</p>{picture(i)}<ul class="tools">'
        + "".join(f"<li><b>{escape(t)}</b><span>{escape(x)}</span></li>" for t, x in tools) + "</ul></div></section>"
        for k, (i, n, d, _, tools) in enumerate(GROUPS))
    body = f"""
<section class="band page"><div class="in"><p class="crumb"><a href="../">MacUtils Suite</a> / Features</p><h1>All 98 tools in MacUtils Suite</h1>
<p>Every tool below is free. You install, turn off or remove each one in Settings, Features.</p>
<label class="filter" for="q">Find a tool<input id="q" type="search" placeholder="clipboard, scroll, battery" autocomplete="off"></label>
<nav class="jump" aria-label="Categories">{jump}</nav></div></section>
<p class="band" id="none" role="status" hidden>No tool matches. Try a shorter word.</p>
{sections}
<section class="band end"><div class="in"><h2>Start with the ones you need</h2><div class="cta"><a class="btn" href="{DMG}">Download MacUtils Suite {VERSION}</a><a class="btn alt" href="../install/">How to install</a></div></div></section>
"""
    script = """
<script>{const q=document.getElementById('q'),none=document.getElementById('none'),s=[...document.querySelectorAll('section[id]')];
q.addEventListener('input',()=>{const w=q.value.trim().toLowerCase().split(/\\s+/).filter(Boolean);let any=false;for(const p of document.querySelectorAll('.pic'))p.hidden=w.length>0;
for(const x of s){const head=x.querySelector('h2').textContent.toLowerCase();let n=0;for(const li of x.querySelectorAll('.tools li')){const t=head+' '+li.textContent.toLowerCase(),ok=w.every(k=>t.includes(k));li.hidden=!ok;n+=ok}
x.hidden=!n;any=any||n>0}none.hidden=any})}</script>"""
    names = [(t, x, i) for i, _, _, _, tools in GROUPS for t, x in tools]
    page("features/", title, desc, body, [
        AUTHOR, web("features/", title, desc, "CollectionPage"), crumbs("features/", "Features"),
        {"@type": "ItemList", "name": "Tools in MacUtils Suite", "numberOfItems": len(names), "itemListElement": [
            {"@type": "ListItem", "position": k + 1, "name": t, "description": x, "url": f"{SITE}features/#{i}"}
            for k, (t, x, i) in enumerate(names)]}], script=script)


def compare():
    title = "One Free App Instead of Stats, Rectangle, AltTab and More"
    desc = "See which single-purpose Mac apps MacUtils Suite can replace, from system monitors to window managers, and when the dedicated app is the better choice."
    rows = "".join(f'<tr><th scope="row">{escape(j)}</th><td data-l="Often done with">{escape(a)}</td><td data-l="In MacUtils Suite">{escape(m)}</td><td data-l="Keep the other app if">{escape(k)}</td></tr>'
                   for j, a, m, k in COMPARE)
    body = f"""
<section class="band page"><div class="in"><p class="crumb"><a href="../">MacUtils Suite</a> / Compare</p><h1>One free app instead of several small ones</h1>
<p>MacUtils Suite covers the everyday side of these jobs in one free app with one updater. The dedicated apps often go deeper, so the last column says when to keep them.</p></div></section>
<section class="band"><div class="in"><h2>Job by job</h2><div class="wrap"><table class="stack"><thead><tr><th scope="col">Job</th><th scope="col">Often done with</th><th scope="col">In MacUtils Suite</th><th scope="col">Keep the other app if</th></tr></thead><tbody>{rows}</tbody></table></div></div></section>
<section class="band tint"><div class="in prose"><h2>When one app is the better fit</h2>
<ul><li>You want one place for settings, permissions and updates.</li><li>You use the basics of several tools, and none of them in depth.</li><li>You prefer free software whose source code you can read.</li></ul>
<h2>When it is not</h2>
<ul><li>You have macOS 13 or earlier.</li><li>You have an Intel Mac and need an app proven on it. The Intel version is a beta.</li><li>You need apps that Apple has notarized. MacUtils Suite is signed, but not notarized.</li><li>You need fan control on a Mac that blocks the helper. See <a href="../install/#fan-control">fan control</a>.</li></ul>
<h2>Run one tool for each job</h2><p>Two apps that snap windows, reverse scrolling or remap the same key will compete. Turn the feature off in one of them before you turn it on in the other.</p></div></section>
<section class="band end"><div class="in"><h2>Compare it on your own Mac</h2><div class="cta"><a class="btn" href="{DMG}">Download MacUtils Suite {VERSION}</a><a class="btn alt" href="../features/">See all 98 tools</a></div></div></section>
"""
    page("compare/", title, desc, body, [AUTHOR, web("compare/", title, desc), crumbs("compare/", "Compare")])


def install():
    title = "How to Install MacUtils Suite on Mac (and Uninstall It)"
    desc = "Install MacUtils Suite on an Apple silicon Mac: download the DMG, approve it with Open Anyway, choose permissions, update it, or remove it completely."
    steps = [("Download the DMG", f"Get MacUtilsSuite-{VERSION}.dmg from the GitHub release and open it."),
             ("Drag it to Applications", "Drag the MacUtils Suite icon onto the Applications folder in the window that opens."),
             ("Open it and approve it once", "Open MacUtils Suite from Applications. If macOS blocks it, go to System Settings, Privacy & Security, scroll to Security and click Open Anyway."),
             ("Choose your tools", "Pick a language, then a bundle or single tools. You can change this later in Settings, Features.")]
    body = f"""
<section class="band page"><div class="in"><p class="crumb"><a href="../">MacUtils Suite</a> / Install</p><h1>Install MacUtils Suite on your Mac</h1>
<p>You need a Mac with Apple silicon (M1 or later) and macOS 14 Sonoma or later. It takes about two minutes. On an Intel Mac, get the <a href="{INTEL}">Intel beta</a> instead.</p>
<div class="cta"><a class="btn" href="{DMG}">Download version {VERSION}</a><a class="btn alt" href="{REPO}/releases">All releases</a></div></div></section>
<section class="band"><div class="in"><h2>Steps</h2><ol class="steps">{"".join(f"<li><b>{escape(a)}.</b> {escape(b)}</li>" for a, b in steps)}</ol></div></section>
<section class="band tint"><div class="in prose">
<h2 id="open-anyway">Why macOS asks you to confirm</h2><p>Apple notarizes apps from paid developer accounts. MacUtils Suite is signed with the project's own certificate and is not notarized, so macOS blocks the first launch until you choose Open Anyway. The source code is public, and each release lists a SHA-256 checksum for its files.</p>
<p>To check your download, run <code>shasum -a 256 ~/Downloads/MacUtilsSuite-{VERSION}.dmg</code> and compare the result with the <a href="{REPO}/releases/tag/v{VERSION}">release page</a>.</p>
<h2 id="permissions">Permissions it may ask for</h2><p>The app asks only when a tool you installed needs access.</p>
<ul><li><b>Accessibility:</b> window tools, the switcher, and mouse and keyboard tools.</li><li><b>Screen Recording:</b> screenshots, recordings and window previews.</li><li><b>Input Monitoring:</b> mouse buttons that arrive as keys.</li><li><b>Full Disk Access:</b> the cleaner and the uninstaller.</li></ul>
<p>The <a href="{REPO}/blob/main/docs/PERMISSIONS.md">permissions guide</a> explains each one and what stops working without it.</p>
<h2 id="updates">Updates</h2><p>The app checks GitHub for a new version and can install it for you. Turn the check off in Settings if you prefer to download updates yourself.</p>
<h2 id="fan-control">Fan control</h2><p>Fan speeds show without extra steps. Automatic mode, manual speeds and curves use a background helper, and some Macs block it because the app has no Apple Developer ID. If yours does, macOS keeps control of the fans and the rest of the app works as usual.</p>
<h2 id="uninstall">Uninstall</h2><ol><li>Open MacUtils Suite, Settings, Advanced.</li><li>Click Uninstall.</li></ol><p>This removes the app, its helper and its settings, and puts back the macOS preferences it changed. Settings copies you keep in iCloud Drive stay there.</p>
<h2 id="help">If something does not work</h2><p>Start with the <a href="{REPO}/blob/main/docs/TROUBLESHOOTING.md">troubleshooting guide</a>, or <a href="{REPO}/issues">open an issue</a> with your Mac model and macOS version.</p></div></section>
"""
    page("install/", title, desc, body, [
        AUTHOR, web("install/", title, desc), crumbs("install/", "Install"),
        {"@type": "HowTo", "name": "Install MacUtils Suite on a Mac", "totalTime": "PT2M", "step": [
            {"@type": "HowToStep", "position": k + 1, "name": a, "text": b} for k, (a, b) in enumerate(steps)]}])


def llms():
    out = [f"# MacUtils Suite\n\n> Free, open-source Mac app (GPL-3.0-or-later) that puts 98 optional tools in the menu bar: system monitor, window manager, mouse and keyboard settings, clipboard history, screenshots with OCR, volume per app, Finder extras and a Dynamic Island for the notch. For Apple silicon Macs with macOS 14 or later, with a beta for Intel.\n",
           f"- Current version: {VERSION}, released {RELEASED}\n- Price: free, no account, ads or subscription\n- Requires: Apple silicon (M1 or later), macOS 14 or later. Intel: beta, separate download\n- Languages: 18\n- Developer: Anglerson\n- Based on: Vorssaint Utils (GPL-3.0)\n- Signed but not notarized: macOS asks for Open Anyway on the first launch\n- Fan control, including Automatic mode, needs a helper that some Macs block\n",
           "## Pages\n",
           f"- [Home]({SITE}): overview, screenshots and questions\n- [All 98 tools]({SITE}features/): every tool with a one-line description\n- [Compare]({SITE}compare/): which single-purpose apps it can replace, and when not to\n- [Install]({SITE}install/): install, permissions, updates and uninstall\n",
           f"## New in {VERSION}\n",
           "".join(f"- {x}\n" for x in NEWS),
           "## Reference\n",
           f"- [Source code]({REPO})\n- [Releases]({REPO}/releases)\n- [Changelog]({REPO}/blob/main/CHANGELOG.md)\n- [Privacy]({REPO}/blob/main/docs/PRIVACY.md): every network connection the app can make\n- [Permissions]({REPO}/blob/main/docs/PERMISSIONS.md)\n- [Troubleshooting]({REPO}/blob/main/docs/TROUBLESHOOTING.md)\n"]
    short = "\n".join(out)
    (DOCS / "llms.txt").write_text(short)
    tools = "".join(f"\n## {n}\n\n{d}\n\n" + "".join(f"- {t}: {x}\n" for t, x in ts) for _, n, d, _, ts in GROUPS)
    faq = "\n## Questions and answers\n" + "".join(f"\n### {q}\n\n{a}\n" for q, a in FAQ)
    comp = "\n## Compared with single-purpose apps\n\n" + "".join(f"- {j} (often {a}): {m} Keep the other app if: {k[0].lower() + k[1:]}\n" for j, a, m, k in COMPARE)
    (DOCS / "llms-full.txt").write_text(short + tools + comp + faq)


def pictures(path):
    """The large pictures of a page, for the image results of search engines."""
    names = sorted(set(re.findall(r"assets/([\w-]+\.webp) \d{4}w", (DOCS / path / "index.html").read_text())))
    return "".join(f"<image:image><image:loc>{SITE}assets/{n}</image:loc></image:image>" for n in names)


def main():
    source = (ROOT / "Sources/MacUtilsSuite/Core/FeatureCatalog.swift").read_text()
    cases = re.sub(r"//.*", "", source[source.index("enum AppFeature:"):].split("\n}", 1)[0])
    expected = len(re.findall(r"\w+", " ".join(re.findall(r"case ([\w,\s]+?)(?=\bcase\b|$)", cases))))
    total = sum(len(g[4]) for g in GROUPS)
    if total != expected or total != 98:
        raise SystemExit(f"The site lists {total} tools and the app has {expected}. Update GROUPS and the 98 in the text.")
    home(), features(), compare(), install(), llms()
    pages = ["", "features/", "compare/", "install/"]
    (DOCS / "sitemap.xml").write_text('<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:image="http://www.google.com/schemas/sitemap-image/1.1">\n'
                                      + "".join(f"  <url><loc>{SITE}{p}</loc><lastmod>{UPDATED}</lastmod>{pictures(p)}</url>\n" for p in pages) + "</urlset>\n")
    (DOCS / f"{INDEXNOW}.txt").write_text(INDEXNOW)
    (DOCS / ".nojekyll").write_text("")
    print(f"Site written: {len(pages)} pages, {total} tools, version {VERSION}")


if __name__ == "__main__":
    main()
