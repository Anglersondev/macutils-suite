// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// Something the Mac itself does, ready to put on a mouse button without
/// knowing which keys trigger it. Raw values persist inside the mappings
/// dictionary; never rename them.
enum MouseSystemAction: String, CaseIterable, Hashable {
    // Windows and desktops
    case missionControl, appWindows, showDesktop, launchpad, spaceLeft, spaceRight
    // Navigation
    case back, forward, middleClick, newTab, closeTab, reopenTab, zoomIn, zoomOut
    // Music and volume
    case playPause, nextTrack, previousTrack, volumeUp, volumeDown, mute
    // System
    case screenshotArea, screenshotFull, screenshotOptions, lockScreen, lookUp, spotlight, doNothing

    enum Group: CaseIterable {
        case desktops, navigation, media, system
    }

    var group: Group {
        switch self {
        case .missionControl, .appWindows, .showDesktop, .launchpad, .spaceLeft, .spaceRight:
            return .desktops
        case .back, .forward, .middleClick, .newTab, .closeTab, .reopenTab, .zoomIn, .zoomOut:
            return .navigation
        case .playPause, .nextTrack, .previousTrack, .volumeUp, .volumeDown, .mute:
            return .media
        case .screenshotArea, .screenshotFull, .screenshotOptions, .lockScreen, .lookUp, .spotlight, .doNothing:
            return .system
        }
    }

    var symbolName: String {
        switch self {
        case .missionControl: return "rectangle.3.group"
        case .appWindows: return "rectangle.stack"
        case .showDesktop: return "menubar.dock.rectangle"
        case .launchpad: return "square.grid.3x3"
        case .spaceLeft: return "arrow.left.square"
        case .spaceRight: return "arrow.right.square"
        case .back: return "chevron.backward"
        case .forward: return "chevron.forward"
        case .middleClick: return "computermouse"
        case .newTab: return "plus.square.on.square"
        case .closeTab: return "xmark.square"
        case .reopenTab: return "arrow.uturn.backward.square"
        case .zoomIn: return "plus.magnifyingglass"
        case .zoomOut: return "minus.magnifyingglass"
        case .playPause: return "playpause"
        case .nextTrack: return "forward"
        case .previousTrack: return "backward"
        case .volumeUp: return "speaker.plus"
        case .volumeDown: return "speaker.minus"
        case .mute: return "speaker.slash"
        case .screenshotArea: return "camera.viewfinder"
        case .screenshotFull: return "camera"
        case .screenshotOptions: return "camera.aperture"
        case .lockScreen: return "lock"
        case .lookUp: return "character.book.closed"
        case .spotlight: return "magnifyingglass"
        case .doNothing: return "nosign"
        }
    }
}

/// What an extra mouse button does. Mappings keep the storage they always
/// had, a dictionary of button number to text, and a recorded combination is
/// still written exactly as every other shortcut in the app, so mappings
/// saved before the action list existed read back unchanged. Every other
/// kind carries a prefix that can never parse as a shortcut.
enum MouseButtonAction: Hashable {
    case shortcut(GlobalShortcut)
    case system(MouseSystemAction)
    case windowLayout(WindowLayoutAction)
    case tool(RadialMenuTool)
    case quickToggle(RadialMenuQuickToggle)
    case openApp(path: String)
    case openURL(String)

    private static let systemPrefix = "system:"
    private static let layoutPrefix = "layout:"
    private static let toolPrefix = "tool:"
    private static let togglePrefix = "toggle:"
    private static let appPrefix = "app:"
    private static let urlPrefix = "url:"
    /// A stored path or address is text from a preferences file that can be
    /// edited by hand; anything this long is not one.
    static let maximumPayloadLength = 2048
    /// Marks the clicks an action makes up (Back, Forward, middle click) so
    /// the button tap lets them through instead of taking them back.
    static let synthesizedClickMarker: Int64 = 0x4D42_4143

    var storageValue: String {
        switch self {
        case .shortcut(let shortcut): return shortcut.storageValue
        case .system(let action): return Self.systemPrefix + action.rawValue
        case .windowLayout(let action): return Self.layoutPrefix + action.rawValue
        case .tool(let tool): return Self.toolPrefix + tool.rawValue
        case .quickToggle(let toggle): return Self.togglePrefix + toggle.rawValue
        case .openApp(let path): return Self.appPrefix + path
        case .openURL(let address): return Self.urlPrefix + address
        }
    }

    init?(storageValue raw: String) {
        self.init(storageValue: raw, requiringShortcutModifier: true)
    }

    init?(storageValue raw: String, requiringShortcutModifier: Bool) {
        func payload(_ prefix: String) -> String? {
            raw.hasPrefix(prefix) ? String(raw.dropFirst(prefix.count)) : nil
        }
        if let value = payload(Self.systemPrefix) {
            guard let action = MouseSystemAction(rawValue: value) else { return nil }
            self = .system(action)
        } else if let value = payload(Self.layoutPrefix) {
            guard let action = WindowLayoutAction(rawValue: value) else { return nil }
            self = .windowLayout(action)
        } else if let value = payload(Self.toolPrefix) {
            guard let tool = RadialMenuTool(rawValue: value) else { return nil }
            self = .tool(tool)
        } else if let value = payload(Self.togglePrefix) {
            guard let toggle = RadialMenuQuickToggle(rawValue: value) else { return nil }
            self = .quickToggle(toggle)
        } else if let value = payload(Self.appPrefix) {
            guard Self.isApplicationPath(value) else { return nil }
            self = .openApp(path: value)
        } else if let value = payload(Self.urlPrefix) {
            guard let address = Self.webAddress(value) else { return nil }
            self = .openURL(address)
        } else if let shortcut = GlobalShortcut(storageValue: raw, requiringModifier: requiringShortcutModifier) {
            self = .shortcut(shortcut)
        } else {
            return nil
        }
    }

    /// An absolute path to an application bundle. Whether it is still a real
    /// app is checked again when the button opens it.
    static func isApplicationPath(_ path: String) -> Bool {
        path.hasPrefix("/") && path.utf8.count <= maximumPayloadLength
            && !path.contains("\0") && path.lowercased().hasSuffix(".app")
    }

    /// The web address a typed text stands for, with https added when the
    /// person typed only the site, or nil when it is not a web address.
    static func webAddress(_ typed: String) -> String? {
        let text = typed.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, text.utf8.count <= maximumPayloadLength, !text.contains(" ") else { return nil }
        let candidate = text.contains("://") ? text : "https://" + text
        guard let url = URL(string: candidate),
              let scheme = url.scheme?.lowercased(), scheme == "https" || scheme == "http",
              let host = url.host, host.contains(".") || host == "localhost"
        else { return nil }
        return url.absoluteString
    }

    var requiresPostedEvents: Bool {
        guard case .system(let action) = self else { return false }
        return action != .missionControl && action != .launchpad && action != .doNothing
    }

    /// True for the one action that only stops a button from doing what it
    /// did before.
    var isDoNothing: Bool { self == .system(.doNothing) }
}
