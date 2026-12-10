// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import CoreGraphics
import Foundation

/// One line of the key remapping list: "when I press this, press that".
struct KeyRemapRule: Equatable, Identifiable {
    let source: GlobalShortcut
    let target: GlobalShortcut
    var id: String { source.storageValue }
}

/// The pure half of key remapping: how rules persist and which rule a key
/// press falls under.
enum KeyRemapSupport {
    /// Rules persist as a plain dictionary of original key to new key, both in
    /// the storage form every other shortcut in the app uses. Anything that
    /// does not parse is dropped rather than trusted.
    static func decode(_ raw: [String: String]?) -> [KeyRemapRule] {
        guard let raw else { return [] }
        var rules: [KeyRemapRule] = []
        for (from, to) in raw {
            guard let source = GlobalShortcut(storageValue: from, requiringModifier: false),
                  let target = GlobalShortcut(storageValue: to, requiringModifier: false),
                  source != target else { continue }
            rules.append(KeyRemapRule(source: source, target: target))
        }
        return sorted(rules)
    }

    static func encode(_ rules: [KeyRemapRule]) -> [String: String] {
        var raw: [String: String] = [:]
        for rule in rules where rule.source != rule.target {
            raw[rule.source.storageValue] = rule.target.storageValue
        }
        return raw
    }

    /// A stable order, so the list never reshuffles between visits.
    static func sorted(_ rules: [KeyRemapRule]) -> [KeyRemapRule] {
        rules.sorted {
            ($0.source.keyCode, $0.source.modifiers.rawValue) < ($1.source.keyCode, $1.source.modifiers.rawValue)
        }
    }

    /// What to do with one key event.
    struct Resolution: Equatable {
        let keyCode: Int64
        /// Nil keeps whatever modifiers are held: a plain key standing in for
        /// another plain key, so Shift, Command and the rest keep working on
        /// the new key exactly as they did on the old one.
        let flags: CGEventFlags?
    }

    /// The rules, indexed for the one lookup each key press makes.
    struct Table {
        private struct Combination: Hashable {
            let keyCode: Int64
            let modifiers: Int
        }

        private var exact: [Combination: Resolution] = [:]
        private var plain: [Int64: Resolution] = [:]

        var isEmpty: Bool { exact.isEmpty && plain.isEmpty }

        init(rules: [KeyRemapRule] = []) {
            for rule in rules where rule.source != rule.target {
                if rule.source.modifiers.isEmpty && rule.target.modifiers.isEmpty {
                    plain[rule.source.keyCode] = Resolution(keyCode: rule.target.keyCode, flags: nil)
                } else {
                    let combination = Combination(keyCode: rule.source.keyCode,
                                                  modifiers: rule.source.modifiers.rawValue)
                    exact[combination] = Resolution(keyCode: rule.target.keyCode,
                                                    flags: rule.target.syntheticEventFlags)
                }
            }
        }

        /// A rule recorded with modifiers answers only that exact combination.
        /// A plain key swapped for a plain key answers under any modifiers.
        func resolution(keyCode: Int64, modifiers: GlobalShortcutModifiers) -> Resolution? {
            exact[Combination(keyCode: keyCode, modifiers: modifiers.rawValue)] ?? plain[keyCode]
        }
    }

    /// The modifier bits a rule may replace. Caps Lock and the rest stay.
    static let replaceableFlags: CGEventFlags = [
        .maskControl, .maskAlternate, .maskShift, .maskCommand, .maskSecondaryFn, .maskNumericPad,
    ]

    static func flags(_ current: CGEventFlags, applying resolution: Resolution) -> CGEventFlags {
        guard let replacement = resolution.flags else { return current }
        return current.subtracting(replaceableFlags).union(replacement)
    }
}
