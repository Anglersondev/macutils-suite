// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import CoreGraphics
import Foundation

enum KeyRemapSource: Equatable {
    case key(GlobalShortcut)
    case media(Int)

    init?(storageValue: String) {
        if storageValue.hasPrefix("media:") {
            guard let code = Int(storageValue.dropFirst(6)), (0...255).contains(code) else { return nil }
            self = .media(code)
        } else {
            guard let key = GlobalShortcut(storageValue: storageValue, requiringModifier: false) else { return nil }
            self = .key(key)
        }
    }

    var storageValue: String {
        switch self {
        case .key(let key): return key.storageValue
        case .media(let code): return "media:\(code)"
        }
    }

    var key: GlobalShortcut? {
        if case .key(let value) = self { return value }
        return nil
    }

    var sortOrder: (Int, Int64, Int) {
        switch self {
        case .key(let key): return (0, key.keyCode, key.modifiers.rawValue)
        case .media(let code): return (1, Int64(code), 0)
        }
    }
}

/// The key, combination or media control to replace and its new action.
struct KeyRemapRule: Equatable, Identifiable {
    let source: KeyRemapSource
    let target: MouseButtonAction
    var id: String { source.storageValue }
    var isIdentity: Bool { source.key.map { target == .shortcut($0) } ?? false }

    var needsPostAccess: Bool {
        // Regular key-to-key rules rewrite the original event. A media
        // control has no keyboard event to rewrite and posts its destination.
        if case .media = source, case .shortcut = target { return true }
        return target.requiresPostedEvents
    }
}

/// Storage and event matching for remaps.
enum KeyRemapSupport {
    /// Existing shortcut destinations keep their original spelling. Other
    /// destinations use the same typed prefixes as the mouse actions.
    static func decode(_ raw: [String: String]?) -> [KeyRemapRule] {
        guard let raw else { return [] }
        let rules = raw.compactMap { from, to -> KeyRemapRule? in
            guard let source = KeyRemapSource(storageValue: from),
                  let target = MouseButtonAction(storageValue: to, requiringShortcutModifier: false)
            else { return nil }
            let rule = KeyRemapRule(source: source, target: target)
            return rule.isIdentity ? nil : rule
        }
        return rules.sorted {
            $0.source.sortOrder < $1.source.sortOrder
        }
    }

    static func encode(_ rules: [KeyRemapRule]) -> [String: String] {
        var raw: [String: String] = [:]
        for rule in rules where !rule.isIdentity {
            raw[rule.source.storageValue] = rule.target.storageValue
        }
        return raw
    }

    enum Resolution: Equatable {
        case rewrite(GlobalShortcut, preservingModifiers: Bool)
        case perform(MouseButtonAction)
    }

    struct Table {
        private var exact: [GlobalShortcut: Resolution] = [:]
        private var plain: [Int64: Resolution] = [:]

        private(set) var media: [Int: MouseButtonAction] = [:]

        var isEmpty: Bool { exact.isEmpty && plain.isEmpty && media.isEmpty }

        init(rules: [KeyRemapRule] = []) {
            for rule in rules where !rule.isIdentity {
                guard case .key(let key) = rule.source else {
                    if case .media(let code) = rule.source { media[code] = rule.target }
                    continue
                }
                if case .shortcut(let shortcut) = rule.target {
                    if key.modifiers.isEmpty && shortcut.modifiers.isEmpty {
                        plain[key.keyCode] = .rewrite(shortcut, preservingModifiers: true)
                    } else {
                        exact[key] = .rewrite(shortcut, preservingModifiers: false)
                    }
                } else {
                    // A bare F4 action must leave Command-F4 and other
                    // combinations alone unless they have their own rule.
                    exact[key] = .perform(rule.target)
                }
            }
        }

        func resolution(keyCode: Int64, modifiers: GlobalShortcutModifiers) -> Resolution? {
            exact[GlobalShortcut(keyCode: keyCode, modifiers: modifiers)] ?? plain[keyCode]
        }
    }

    /// Keeps key-up paired with key-down even when the user releases
    /// modifiers first. An action runs once per press, never on autorepeat.
    struct HeldKeys {
        private var resolutions: [Int64: Resolution] = [:]

        mutating func resolve(keyCode: Int64, modifiers: GlobalShortcutModifiers,
                              isDown: Bool, isRepeat: Bool, acceptingNewPresses: Bool,
                              table: Table) -> (resolution: Resolution, firstPress: Bool)? {
            if !isDown {
                return resolutions.removeValue(forKey: keyCode).map { ($0, false) }
            }
            if let held = resolutions[keyCode] { return (held, false) }
            guard acceptingNewPresses,
                  let resolution = table.resolution(keyCode: keyCode, modifiers: modifiers)
            else { return nil }
            if isRepeat, case .perform = resolution { return nil }
            resolutions[keyCode] = resolution
            return (resolution, true)
        }
    }

    private static let keyFlags: CGEventFlags = [.maskSecondaryFn, .maskNumericPad]
    private static let replaceableFlags: CGEventFlags = [
        .maskControl, .maskAlternate, .maskShift, .maskCommand, .maskSecondaryFn, .maskNumericPad,
    ]

    static func flags(_ current: CGEventFlags, for target: GlobalShortcut,
                      preservingModifiers: Bool) -> CGEventFlags {
        let mask = preservingModifiers ? keyFlags : replaceableFlags
        return current.subtracting(mask).union(target.syntheticEventFlags)
    }
}
