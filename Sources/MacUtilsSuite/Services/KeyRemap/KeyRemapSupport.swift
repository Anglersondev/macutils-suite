// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import CoreGraphics
import Foundation

/// A key or combination and the shortcut or action it replaces it with.
struct KeyRemapRule: Equatable, Identifiable {
    let source: GlobalShortcut
    let target: MouseButtonAction
    var id: String { source.storageValue }
    var isIdentity: Bool { target == .shortcut(source) }
}

/// Storage and event matching for remaps.
enum KeyRemapSupport {
    /// Existing shortcut destinations keep their original spelling. Other
    /// destinations use the same typed prefixes as the mouse actions.
    static func decode(_ raw: [String: String]?) -> [KeyRemapRule] {
        guard let raw else { return [] }
        let rules = raw.compactMap { from, to -> KeyRemapRule? in
            guard let source = GlobalShortcut(storageValue: from, requiringModifier: false),
                  let target = MouseButtonAction(storageValue: to, requiringShortcutModifier: false)
            else { return nil }
            let rule = KeyRemapRule(source: source, target: target)
            return rule.isIdentity ? nil : rule
        }
        return rules.sorted {
            ($0.source.keyCode, $0.source.modifiers.rawValue) < ($1.source.keyCode, $1.source.modifiers.rawValue)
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

        var isEmpty: Bool { exact.isEmpty && plain.isEmpty }

        init(rules: [KeyRemapRule] = []) {
            for rule in rules where !rule.isIdentity {
                if case .shortcut(let shortcut) = rule.target {
                    if rule.source.modifiers.isEmpty && shortcut.modifiers.isEmpty {
                        plain[rule.source.keyCode] = .rewrite(shortcut, preservingModifiers: true)
                    } else {
                        exact[rule.source] = .rewrite(shortcut, preservingModifiers: false)
                    }
                } else {
                    // A bare F4 action must leave Command-F4 and other
                    // combinations alone unless they have their own rule.
                    exact[rule.source] = .perform(rule.target)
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
