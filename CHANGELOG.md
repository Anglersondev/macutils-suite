# Changelog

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
