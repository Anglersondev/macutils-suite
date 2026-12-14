// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import CoreGraphics
import Foundation

enum KeyRemapSource: Equatable {
    case key(GlobalShortcut)
    case media(Int)
    case hid(MouseHIDSupport.Usage)

    init?(storageValue: String) {
        if storageValue.hasPrefix("media:") {
            guard let code = Int(storageValue.dropFirst(6)), (0...255).contains(code) else { return nil }
            self = .media(code)
        } else if storageValue.hasPrefix("hid:") {
            let parts = storageValue.split(separator: ":")
            guard parts.count == 3, let page = UInt32(parts[1]), let code = UInt32(parts[2]) else { return nil }
            let usage = MouseHIDSupport.Usage(page: page, usage: code)
            guard Self.isSpecialHIDUsage(usage) else { return nil }
            self = .hid(usage)
        } else {
            guard let key = GlobalShortcut(storageValue: storageValue, requiringModifier: false) else { return nil }
            self = .key(key)
        }
    }

    var storageValue: String {
        switch self {
        case .key(let key): return key.storageValue
        case .media(let code): return "media:\(code)"
        case .hid(let usage): return "hid:\(usage.page):\(usage.usage)"
        }
    }

    static let vendorConsumerPage: UInt32 = 0xFF0C

    static func isSpecialHIDUsage(_ usage: MouseHIDSupport.Usage) -> Bool {
        switch usage.page {
        case MouseHIDSupport.consumerPage:
            return (1...0xFFFF).contains(usage.usage) && usage.usage != 0x238
                && MouseHIDSupport.mediaKeyType(forUsage: usage.usage) == nil
        case vendorConsumerPage:
            return (1...0x2FF).contains(usage.usage)
        default:
            return false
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
        case .hid(let usage): return (2, Int64(usage.page), Int(usage.usage))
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
        // A special control posts its destination when there is no keyboard event to rewrite.
        if source.key == nil, case .shortcut = target { return true }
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
        private(set) var hid: [MouseHIDSupport.Usage: MouseButtonAction] = [:]

        var isEmpty: Bool { exact.isEmpty && plain.isEmpty && media.isEmpty && hid.isEmpty }

        init(rules: [KeyRemapRule] = []) {
            for rule in rules where !rule.isIdentity {
                guard case .key(let key) = rule.source else {
                    if case .media(let code) = rule.source { media[code] = rule.target }
                    if case .hid(let usage) = rule.source { hid[usage] = rule.target }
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

    /// A physical action can be reported by more than one HID collection.
    /// Only its first press starts an action until every collection releases it.
    struct HeldHIDKeys {
        private var held: [UInt: Set<MouseHIDSupport.Usage>] = [:]

        mutating func update(device: UInt, usage: MouseHIDSupport.Usage, pressed: Bool) -> Bool {
            if !pressed {
                held[device]?.remove(usage)
                if held[device]?.isEmpty == true { held[device] = nil }
                return false
            }
            let firstPress = !held.values.contains { $0.contains(usage) }
            held[device, default: []].insert(usage)
            return firstPress
        }

        mutating func remove(device: UInt) {
            held[device] = nil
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
            if let held = resolutions[keyCode] {
                if isRepeat { return (held, false) }
                // A fresh hardware press can follow a release lost during a keyboard disconnect.
                // Rewrites must still pair with their original key-up.
                if case .rewrite = held { return (held, false) }
                resolutions[keyCode] = nil
            }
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
