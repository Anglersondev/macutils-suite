# Changelog

## [1.1.2] - 2026-12-28

### Summary

The fans can cool the Mac by themselves, the mini player stays fixed at the top of the screen, and the new Free Up RAM shows which apps to quit. The app takes less than half the space on disk, your settings can back themselves up to iCloud Drive, and there is a first version for Intel Macs.

### Added

- Fan Control has an Automatic mode. Choose it once and the fans speed up as the Mac heats up, reaching full speed at 92 °C. It starts again after a restart, a wake or an app update.
- Free Up RAM, an optional tool: see memory pressure and the apps using the most memory, quit or restart them, and read how much memory came back. There is no "clean memory" button, because those do not help.
- Mini player: fold it into a small tab that keeps playing, or drag its edges to any size. It remembers its size and place.
- Settings can back themselves up to your iCloud Drive. Turn it on in Settings, Advanced, and use Restore from iCloud after reinstalling the app or on another Mac. It is off until you choose it, and your Scratchpad notes and clipboard history are never included.
- Command Bar finds apps and commands by their initials, such as "vsc" for Visual Studio Code, and can search the web for what you typed. Nothing is sent until you choose that row.
- Command Bar offers to look for files in your home folder when a search finds little, and found files have actions such as Copy Path.
- Dynamic Island timer: a ring for the time left, buttons for 1 or 5 more minutes, and a button to start it again.
- Dynamic Island music: skip 15 seconds back or forward in long recordings and videos.
- Dynamic Island controls: secondary click on Timer or Keep Awake offers common durations.
- Mouse: choose the pointer speed while mouse acceleration is off, from 0.1× to 10×. Use the slider, type a value, pick a ready-made speed or work it out from your mouse's DPI, in Settings, Mouse & Trackpad. The slider is also in the menu bar panel.
- A version for Intel Macs, as a separate download. It has not been tested on a physical Intel Mac yet.

### Performance

- The app takes about 44 MB on disk, down from about 101 MB.
- Fan Control asks for readings half as often while the panel is closed.

### Changed

- The mini player is fixed to the top of the screen, under the menu bar, and slides along the edge. It used to open in the lower corner.
- Mini player is now its own item to install, in Settings, Features, Dynamic Island. If your island already showed it, it stays installed.
- Fan Control is no longer marked as a beta.
- When macOS reports serious heat, Fan Control runs the fans at full speed until it eases. It used to give control back to the system and wait for Apply.
- Settings opens in a larger window on a new install, and its pages no longer cut off or stretch in narrow and wide windows.
- Command Bar lists up to 6 files, ordered by match and last use.

### Fixed

- Fan Control no longer freezes after an app update when macOS keeps the old fan helper. It registers the helper again by itself, and keeps showing fan speeds if macOS blocks it.
- Turning off mouse acceleration stays in effect after you change the tracking speed in System Settings. It used to come back on until the mouse reconnected.
- A Bluetooth mouse that disconnected and came back no longer blocks the app's own uninstaller.
- Screenshot detection no longer deletes one of the two files when you capture two displays at once.
- Finder options no longer interrupt a copy in progress when Finder restarts.
- Screen recordings that end on a still screen keep their full length on Macs that encode slowly.
- Dynamic Island no longer keeps showing "Could not change playback" on the songs that follow an error.
- Dynamic Island battery notices no longer say "low battery" while charging, and they warn at 20% and 10%.
- Dynamic Island Pomodoro page no longer cuts names or shows a scroll bar when a mouse is connected.
- Window Grid arrow keys move to the row above or below on screen.
- Shortcut Cheat Sheet no longer opens over the window switcher while you hold ⌘Tab.
- Modes shows the apps hidden by the previous mode when you switch to another.
- Breaks waits until Presentation Mode ends before it shows a reminder.
- Presentation Mode keeps desktop icons hidden after a display is unplugged and comes back.
- Night Shift in the menu bar follows its schedule and Control Center.
- Translate from Screen translates to Dutch when the app is in Dutch.
- Command Bar no longer leaves out a file named exactly what you typed.

## [1.1.1] - 2026-12-21

### Summary

Choose which apps show Dock previews, paste plain text from Clipboard History, and copy screenshots from Recent Captures. Catalan, Czech and Dutch are now available, with English still used in a few tools.

### Added

- Choose which apps show window previews in the Dock, in Dock Preview settings.
- Paste a text item from Clipboard History as plain text and keep your previous clipboard contents.
- Copy a screenshot directly from Recent Captures. The copy is cancelled if the file changes before it finishes.
- Click the countdown to cancel a screenshot or recording before it starts.
- A Fast option in the recording editor saves video at full resolution and up to 30 fps.
- Turn off the pop-up after a successful text copy in Copy text from screen. QR codes and empty results still show feedback.
- Scratchpad in Dynamic Island remembers the selection and scroll position in each note until you quit.
- Double-click a file on the Shelf to open it.
- Choose any app or website as the player Dynamic Island opens when nothing is playing, in Settings, Dynamic Island, Content, Now Playing. The list includes YouTube Music, YouTube, Spotify, Deezer, Amazon Music, SoundCloud and TIDAL (build 6).
- Mini player: a small web window that stays over other windows, for YouTube, YouTube Music, Instagram, TikTok or any link. Open it from Controls in Dynamic Island. It is optional: turn it off in Settings, Dynamic Island, Content, Controls (build 7).
- Choose the player, or type its link, right in Dynamic Island: click the line that says what opens when nothing is playing (build 7).
- Keep the "Keep awake" button beside Dynamic Island on every page, in Settings, Dynamic Island, Content, Controls (build 7).
- Catalan, Czech and Dutch interface languages.

### Performance

- Menu bar readings redraw only when their displayed values change.
- The volume mixer uses less CPU during playback.
- App Switcher makes fewer accessibility requests and checks rapidly changing window titles less often.
- Scratchpad reuses its editor state when reopening long notes.

### Changed

- Click a reading in the combined menu bar item to open the menu bar panel, even with the app icon hidden. Enable **Click a metric to open its details** in Monitor settings to open the details directly.
- The volume mixer gives quiet apps a stronger boost above 100%. Saved levels keep the same loudness, so a slider above 100% may move down after the update.
- On macOS 27.3, the permission guide handles access limited to selected apps and explains where to manage app and folder access.
- Cleaner leaves device support files unchecked by default and skips build data cleanup while Xcode is open.
- The Music app blocker is now called "Stop media keys from opening Music".
- Dynamic Island is no longer marked as experimental (build 7).

### Fixed

- Key remapping comes back by itself when macOS pauses it, for example after a wake. It used to stay off until you opened MacUtils Suite (build 5).
- Screenshot previews follow the save folder when you change, move or delete it (build 5).
- Quitting during Presentation Mode runs the shortcut chosen for the end, so a Focus it turned on goes off (build 5).
- Quitting while a new screen resolution is on trial puts the previous one back (build 5).
- The size for new Finder windows works again after Finder restarts (build 5).
- Translate from Screen no longer shows an error or an old translation while you switch languages (build 5).
- Fan Control repairs a stale helper registration after a MacUtils Suite update (build 4). On Macs that block the self-signed helper, manual fan speeds and temperature curves require a build signed with Apple Developer ID Application.
- Keys and mouse clicks keep working while MacUtils Suite is busy, including right after the display wakes.
- Saving a setting in the background no longer freezes the app, including when you quit with Super key on.
- Super key keeps the mappings of other keys on each keyboard, checks them again after wake or reconnection and restores the original key when turned off.
- Cleaning Mode keeps the keyboard locked even when the app is busy.
- The mouse Back and Forward buttons work in Open and Save dialogs.
- Focus Follows Mouse works with Finder and leaves recently closed windows closed.
- Quit on Close works again on macOS 14 and 15.
- The menu bar panel, Settings and its dropdowns open on the current Space, including over a full-screen app.
- Window Layout shortcuts report when an app refuses access to its windows and leave other apps' windows in place.
- App Switcher finds more windows on other desktops and lists the Premiere Pro project window.
- Dock Preview stays open while you use a window's context menu.
- On macOS 27, Dynamic Island opens by click, gesture or hover next to the camera cutout, animates when closing, and keeps the Shelf drop target visible while you drag files.
- The volume mixer no longer cuts the sound when a slider passes 100%, lets you mute an app while switching outputs and shows one volume indicator per key press.
- Keep Awake's power rule ends a session with no time limit after you unplug the Mac, even after a restart.
- Displays retries turning a monitor back on after wake and remembers its brightness when it reconnects with a new ID.
- Screen Recorder keeps the last still scene to the end and no longer stops when macOS wrongly reports zero free space.
- Finder cut and paste, multiline snippets, Command Bar and Clipboard History follow the active keyboard layout, such as Dvorak and Turkish F.
- Finder New File appears on network shares and external disks.
- Restart and Shut Down in Command Bar respect the macOS setting for reopening windows.
- Cleaner opens large groups without freezing.
- App Updates recognizes more Homebrew and build-number updates and skips ambiguous matches.

## [1.1] - 2026-12-17

### Changed

- Lower idle energy use. The Kill Process list, the App Switcher's backup window check, the AirPlay route check and the open Dock Preview refresh let macOS group their timers with other wakeups.

## [1.0] - 2026-12-10

### Added

- Detect standard keys, combinations, Logitech icon keys, and media controls in one recorder. The rule follows the signal macOS receives with or without Fn. **Close and test** closes Settings so the saved rule can run immediately.
- Settings search scrolls to a result without tinting the section or its Features row.

- Standalone Pomodoro in Breaks with configurable focus and break lengths, rounds, and a dismissible floating countdown.
- An optional close-window button on each Dock Preview thumbnail, including minimal previews.
- Explicit Week and Month controls in the Dynamic Island calendar.

- Search for MacUtils Suite tools and macOS actions in the Radial Menu editor, including supercharged Mac screenshots.
- Choose the Dynamic Island background color and transparency with a live preview. Resting glass keeps its own controls.
- Uninstall an optional module from the bottom of its settings page.

- Estimate pointer sensitivity from current and desired DPI with a preview on the native tracking speed slider.
- Key remapping now offers the same searchable actions as mouse button shortcuts, including Mission Control.
- Record Fn–Delete (Forward Delete) as the source or destination of a remap.

- Visual Window Organizer. Drag a miniature to move its window, or drag the selected corner to resize. The organizer includes partially visible windows, shows the Accessibility control when needed, and loads previews only for the chosen display.
- Window grid: every open window as an equal-size tile, grouped by app. Arrow keys and Return pick one; Esc closes it.
- Seven optional tools, each off until installed in Features: focus modes, presentation mode, translate from screen, floating window, shortcut cheat sheet, screen ruler and break reminders.
- Temporary native screenshots. Copy the image or selected text and close the preview to discard the capture, or choose Save on the thumbnail or in the full-screen preview to keep a file.

- Open a native screenshot thumbnail full screen and select words directly on the image with Live Text. Copy the selection with Command-C or use Copy Text to copy the whole image’s text when nothing is selected.

- MacUtils Suite: an all-in-one menu bar toolkit for Apple silicon Macs. System monitor, fan control, window management, clipboard history, mouse and keyboard tools, screenshots, screen recording and more, each installable on its own.
- A visual keyboard for key remapping. Click a source and a destination, or record a key or shortcut on your physical keyboard.
- Mouse tracking speed and button mappings are together in Mouse settings.
- Choose who snaps windows when you drag to an edge: MacUtils Suite, macOS, or neither. The Settings actions now arrange the previous app’s window.
- Stack any pinned monitor readings in multiple pairs, with a live preview of each menu bar column.
- Keep Awake can simulate pointer activity during a session to help prevent idle locking.
- Mouse button shortcuts recognise side buttons that a mouse sends as keys or media commands.
- CPU temperature shows the average of the CPU sensors by default, uses the hottest sensor for alerts, and lets you choose.
- A list of every temperature sensor, opened on demand.
- Background processes explained in plain language in the process list.

### Changed

- Redesigned first-run setup with a step sidebar, presets, searchable modules and contextual permissions.
- The active Keep Awake icon defaults to blue in the macOS menu bar. Saved color choices remain selectable.

- Dynamic Island uses a blue active state for Keep Awake on its tile and quick-access button.

- Redesigned the DMG installer around MacUtils Suite’s blue header and a single drag-to-Applications instruction.

- Break reminders use a compact card with fully visible controls. Background timers stop polling during Pomodoro and while reminders are on screen.
- Recent Captures discards decoded thumbnails when the last history view closes and releases the floating history window.

- Settings adapts to the available width and releases its window and previews shortly after closing.

- Wallpaper previews use a 12 MiB decoded thumbnail cache that releases images under memory pressure.
- Blue app branding across Settings, panels, icons, onboarding and the installer, with matching accents for light and dark appearances.
- Settings opens in a compact window with fixed search and consistent page widths. Essentials has a larger heading, tools align beneath each category, and search and navigation use the same selection highlight.
- Settings search recognizes tracking speed and keeps the old pointer jiggle search term.
- CPU temperature readings identify the selected average or hottest mode. The CPU detail shows both readings together.

### Fixed

- Show when key remapping is paused while Settings has focus. A new press can also run its action after a missed key release.

- Open Accessibility settings once when requesting keyboard access and stop the remapper if macOS disables its keyboard tap.
- Copy from the native screenshot panel now puts an image on the clipboard for image paste targets.
- The Keep Awake glyph fits inside its menu bar canvas.
- Switching CPU temperature mode selects the corresponding reading immediately. The temperature alert uses the timestamp of the sensor it evaluates.
