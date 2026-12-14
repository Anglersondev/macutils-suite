// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import Carbon.HIToolbox

/// Carries out what a mouse button was given. Called from the button taps on
/// the main run loop. Key presses go out at once, inside the tap's turn, so
/// they land while the click is still the newest input; anything that opens
/// an app, a window or a tool waits for the tap callback to return first.
enum MouseButtonActionRunner {
    static let synthesizedClickMarker = MouseButtonAction.synthesizedClickMarker

    static func perform(_ action: MouseButtonAction, postShortcut: (GlobalShortcut) -> Void) {
        switch action {
        case .shortcut(let shortcut):
            postShortcut(shortcut)
        case .system(let system):
            perform(system, postShortcut: postShortcut)
        case .windowLayout(let layout):
            DispatchQueue.main.async {
                guard AppFeature.windowLayout.isAvailable, AXIsProcessTrusted() else {
                    NSSound.beep()
                    return
                }
                if case .failure = WindowLayoutService.shared.apply(layout) { NSSound.beep() }
            }
        case .tool(let tool):
            DispatchQueue.main.async {
                guard tool.isRunnable() else {
                    NSSound.beep()
                    return
                }
                RadialMenuService.run(tool)
            }
        case .quickToggle(let toggle):
            DispatchQueue.main.async {
                guard toggle.feature.isAvailable else {
                    NSSound.beep()
                    return
                }
                RadialMenuService.run(toggle)
            }
        case .openApp(let path):
            DispatchQueue.main.async { openApplication(atPath: path) }
        case .openURL(let address):
            DispatchQueue.main.async {
                guard let url = URL(string: address) else { return }
                NSWorkspace.shared.open(url)
            }
        }
    }

    /// The shortcut goes out as a virtual key plus the flags a real press of
    /// it carries, nothing more. No keyboardSetUnicodeString: a forced
    /// character string on a shortcut event breaks menu key equivalent
    /// dispatch in the target app, so the combination would arrive and still
    /// do nothing.
    ///
    /// It enters where the keyboard's own presses enter, so every listener on
    /// the way sees the same press a finger would have made. Sent further
    /// along, it would still reach the app in front but stay invisible to
    /// anything watching the keyboard, which is why a shortcut belonging to
    /// the system or to another app did nothing at all (issue #401).
    static func post(_ shortcut: GlobalShortcut, userData: Int64 = 0) {
        guard shortcut.hasUsableKeyCode else { return }
        let source = CGEventSource(stateID: .hidSystemState)
        guard let down = CGEvent(keyboardEventSource: source,
                                 virtualKey: CGKeyCode(shortcut.keyCode),
                                 keyDown: true),
              let up = CGEvent(keyboardEventSource: source,
                               virtualKey: CGKeyCode(shortcut.keyCode),
                               keyDown: false) else { return }
        let flags = shortcut.syntheticEventFlags
        down.flags = flags
        up.flags = flags
        if userData != 0 {
            down.setIntegerValueField(.eventSourceUserData, value: userData)
            up.setIntegerValueField(.eventSourceUserData, value: userData)
        }
        down.post(tap: .cghidEventTap)
        up.post(tap: .cghidEventTap)
    }

    // MARK: - System actions

    /// The NX_KEYTYPE values the keyboard's media keys carry. Next and
    /// previous use the fast and rewind codes F9 and F7 send, the same pair
    /// the radial menu's media slices post.
    private enum MediaKey {
        static let soundUp: Int32 = 0
        static let soundDown: Int32 = 1
        static let mute: Int32 = 7
        static let play: Int32 = 16
        static let next: Int32 = 19
        static let previous: Int32 = 20
    }

    /// Symbolic hotkey ids the window server assigns to its own commands.
    private enum SystemHotKey {
        static let showDesktop: Int32 = 36
        static let screenshotFull: Int32 = 28
        static let screenshotArea: Int32 = 30
        static let screenshotOptions: Int32 = 184
        static let spotlight: Int32 = 64
        static let lookUp: Int32 = 70
    }

    private static func perform(_ action: MouseSystemAction, postShortcut: (GlobalShortcut) -> Void) {
        switch action {
        case .missionControl:
            if let shortcut = SpaceWindowBridge.overviewShortcut(.missionControl) {
                SpaceWindowBridge.pressSpaceShortcut(shortcut, userData: OwnKeyEvent.actionShortcutMarker)
            } else {
                DispatchQueue.main.async { openFirstApplication(["/System/Applications/Mission Control.app"]) }
            }
        case .appWindows:
            pressRegistered(SpaceWindowBridge.overviewShortcut(.appExpose))
        case .showDesktop:
            pressSystem(SystemHotKey.showDesktop,
                        fallback: GlobalShortcut(keyCode: Int64(kVK_F11), modifiers: []),
                        postShortcut: postShortcut)
        case .launchpad:
            DispatchQueue.main.async {
                // macOS 26 replaced Launchpad with Apps; older systems still have it.
                openFirstApplication(["/System/Applications/Apps.app", "/System/Applications/Launchpad.app"])
            }
        case .spaceLeft:
            pressRegistered(SpaceWindowBridge.spaceShortcut(.left))
        case .spaceRight:
            pressRegistered(SpaceWindowBridge.spaceShortcut(.right))
        case .back:
            click(button: MouseButtonShortcutSupport.backButtonNumber)
        case .forward:
            click(button: MouseButtonShortcutSupport.forwardButtonNumber)
        case .middleClick:
            click(button: 2)
        case .newTab:
            pressCommand("t", fallback: kVK_ANSI_T, postShortcut: postShortcut)
        case .closeTab:
            pressCommand("w", fallback: kVK_ANSI_W, postShortcut: postShortcut)
        case .reopenTab:
            pressCommand("t", fallback: kVK_ANSI_T, shift: true, postShortcut: postShortcut)
        case .zoomIn:
            pressCommand("=", fallback: kVK_ANSI_Equal, postShortcut: postShortcut)
        case .zoomOut:
            pressCommand("-", fallback: kVK_ANSI_Minus, postShortcut: postShortcut)
        case .playPause:
            postMediaKey(MediaKey.play)
        case .nextTrack:
            postMediaKey(MediaKey.next)
        case .previousTrack:
            postMediaKey(MediaKey.previous)
        case .volumeUp:
            postMediaKey(MediaKey.soundUp)
        case .volumeDown:
            postMediaKey(MediaKey.soundDown)
        case .mute:
            postMediaKey(MediaKey.mute)
        case .screenshotArea:
            pressSystem(SystemHotKey.screenshotArea,
                        fallback: GlobalShortcut(keyCode: Int64(kVK_ANSI_4), modifiers: [.command, .shift]),
                        postShortcut: postShortcut)
        case .screenshotFull:
            pressSystem(SystemHotKey.screenshotFull,
                        fallback: GlobalShortcut(keyCode: Int64(kVK_ANSI_3), modifiers: [.command, .shift]),
                        postShortcut: postShortcut)
        case .screenshotOptions:
            pressSystem(SystemHotKey.screenshotOptions,
                        fallback: GlobalShortcut(keyCode: Int64(kVK_ANSI_5), modifiers: [.command, .shift]),
                        postShortcut: postShortcut)
        case .lockScreen:
            pressCommand("q", fallback: kVK_ANSI_Q, control: true, postShortcut: postShortcut)
        case .lookUp:
            pressSystem(SystemHotKey.lookUp,
                        fallback: GlobalShortcut(keyCode: Int64(kVK_ANSI_D), modifiers: [.control, .command]),
                        postShortcut: postShortcut)
        case .spotlight:
            pressSystem(SystemHotKey.spotlight,
                        fallback: GlobalShortcut(keyCode: Int64(kVK_Space), modifiers: [.command]),
                        postShortcut: postShortcut)
        case .doNothing:
            break
        }
    }

    /// A command the system has a registered combination for, honoring the
    /// person's own remap. With the shortcut switched off in System Settings
    /// there is nothing to press, and a beep says so instead of silence.
    private static func pressRegistered(_ shortcut: SpaceWindowBridge.SpaceShortcut?) {
        guard let shortcut else {
            NSSound.beep()
            return
        }
        SpaceWindowBridge.pressSpaceShortcut(shortcut, userData: OwnKeyEvent.actionShortcutMarker)
    }

    private static func pressSystem(_ hotKeyID: Int32, fallback: GlobalShortcut,
                                    postShortcut: (GlobalShortcut) -> Void) {
        if let shortcut = SpaceWindowBridge.systemShortcut(hotKeyID) {
            SpaceWindowBridge.pressSpaceShortcut(shortcut, userData: OwnKeyEvent.actionShortcutMarker)
        } else {
            postShortcut(fallback)
        }
    }

    /// Menu commands are matched by the character they type, so the key is
    /// looked up on the keyboard in use: on a French keyboard Command-W sits
    /// where Z is on an American one.
    private static func pressCommand(_ character: String, fallback: Int, shift: Bool = false,
                                     control: Bool = false, postShortcut: (GlobalShortcut) -> Void) {
        let stroke = MouseNavigationKeys.keyStroke(for: character, command: true)
        var modifiers: GlobalShortcutModifiers = [.command]
        if shift || stroke?.needsShift == true { modifiers.insert(.shift) }
        if control { modifiers.insert(.control) }
        let keyCode = stroke.map { Int64($0.keyCode) } ?? Int64(fallback)
        postShortcut(GlobalShortcut(keyCode: keyCode, modifiers: modifiers))
    }

    /// A whole click of another button, where the pointer is now. Apps that
    /// ignore a click without a click count (opening a link in a new tab, for
    /// one) get a count of one.
    private static func click(button: Int64) {
        let location = CGEvent(source: nil)?.location ?? .zero
        let source = CGEventSource(stateID: .hidSystemState)
        let mouseButton = CGMouseButton(rawValue: UInt32(button)) ?? .center
        for type in [CGEventType.otherMouseDown, .otherMouseUp] {
            guard let event = CGEvent(mouseEventSource: source, mouseType: type,
                                      mouseCursorPosition: location, mouseButton: mouseButton) else { continue }
            event.setIntegerValueField(.mouseEventButtonNumber, value: button)
            event.setIntegerValueField(.mouseEventClickState, value: 1)
            event.setIntegerValueField(.eventSourceUserData, value: synthesizedClickMarker)
            event.post(tap: .cghidEventTap)
        }
    }

    /// The aux-button pair the physical media keys produce, so whatever owns
    /// the media keys (the player, the volume overlay) reacts as to F8 or F12.
    private static func postMediaKey(_ type: Int32) {
        for down in [true, false] {
            let state = down ? 0xA00 : 0xB00
            guard let event = NSEvent.otherEvent(with: .systemDefined,
                                                 location: .zero,
                                                 modifierFlags: NSEvent.ModifierFlags(rawValue: UInt(state)),
                                                 timestamp: ProcessInfo.processInfo.systemUptime,
                                                 windowNumber: 0,
                                                 context: nil,
                                                 subtype: 8,
                                                 data1: (Int(type) << 16) | state,
                                                 data2: -1)
            else { return }
            guard let cgEvent = event.cgEvent else { return }
            cgEvent.setIntegerValueField(.eventSourceUserData, value: OwnKeyEvent.actionShortcutMarker)
            cgEvent.post(tap: .cghidEventTap)
        }
    }

    // MARK: - Apps

    /// Opens only a real application bundle. The path comes from a
    /// preferences file another process of the same user could edit, so a
    /// script or document under an .app name is refused rather than opened.
    private static func openApplication(atPath path: String) {
        let url = URL(fileURLWithPath: path).standardizedFileURL
        var isDirectory: ObjCBool = false
        guard MouseButtonAction.isApplicationPath(url.path),
              FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory),
              isDirectory.boolValue,
              let bundle = Bundle(url: url), bundle.bundleIdentifier != nil,
              (bundle.object(forInfoDictionaryKey: "CFBundlePackageType") as? String ?? "APPL") == "APPL"
        else {
            NSSound.beep()
            return
        }
        NSWorkspace.shared.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration()) { _, error in
            if error != nil { DispatchQueue.main.async { NSSound.beep() } }
        }
    }

    private static func openFirstApplication(_ paths: [String]) {
        guard let path = paths.first(where: { FileManager.default.fileExists(atPath: $0) }) else {
            NSSound.beep()
            return
        }
        NSWorkspace.shared.openApplication(at: URL(fileURLWithPath: path),
                                           configuration: NSWorkspace.OpenConfiguration())
    }
}
