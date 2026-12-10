// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import CoreGraphics
import Foundation

/// The pure half of "side buttons that are not mouse buttons".
///
/// Well-behaved mice send their extra buttons as Button 4/5 and macOS turns
/// those into mouse clicks. Many others (vertical and Bluetooth office mice
/// in particular) send a media key, Back/Forward or a keyboard shortcut
/// instead. macOS then produces a key press with nothing saying it came from
/// the mouse, so an event tap alone cannot tell that button from the real
/// key. The HID report can: it names the device. This file holds how such a
/// signal is identified, stored next to ordinary buttons, named, and matched
/// against the key press macOS makes out of it.
enum MouseHIDSupport {
    static let keyboardPage: UInt32 = 0x07
    static let consumerPage: UInt32 = 0x0C
    static let backUsage: UInt32 = 0x224
    static let forwardUsage: UInt32 = 0x225

    /// One HID usage a mouse can send in place of a button.
    struct Usage: Hashable {
        let page: UInt32
        let usage: UInt32
    }

    /// Only keys and Consumer controls become buttons. Modifiers are what a
    /// mouse holds around its shortcut, not the button itself, and AC Pan is
    /// the horizontal wheel.
    static func isValid(_ usage: Usage) -> Bool {
        switch usage.page {
        case keyboardPage:
            return (0x04...0xFFFF).contains(usage.usage) && !(0xE0...0xE7).contains(usage.usage)
        case consumerPage:
            return usage.usage != 0 && usage.usage != 0x238 && usage.usage <= 0xFFFF
        default:
            return false
        }
    }

    // MARK: - Storage

    /// Mouse button shortcuts persist as a dictionary keyed by button number.
    /// CoreGraphics numbers are 0...31 and the side wheel took -1 and -2, so a
    /// HID signal lives far below both: -(2^32 + page·2^16 + usage). The same
    /// dictionary then holds all three kinds with no new storage format.
    private static let inputBase: Int64 = 0x1_0000_0000

    static func input(for usage: Usage) -> Int64? {
        guard isValid(usage) else { return nil }
        return -(inputBase + (Int64(usage.page) << 16) + Int64(usage.usage))
    }

    static func usage(for input: Int64) -> Usage? {
        guard input <= -inputBase, input > -(inputBase * 2) else { return nil }
        let value = -input - inputBase
        let usage = Usage(page: UInt32(value >> 16), usage: UInt32(value & 0xFFFF))
        return isValid(usage) ? usage : nil
    }

    // MARK: - What macOS makes of a usage

    /// The Quartz event a usage turns into, which is the event to swallow.
    enum Signal: Hashable {
        case key(Int64)
        case media(Int)
        case swipe
    }

    static func signal(for usage: Usage, pressed: Bool) -> Signal? {
        switch usage.page {
        case keyboardPage:
            guard let entry = keys[usage.usage] else { return nil }
            return .key(Int64(entry.code))
        case consumerPage:
            // Back and Forward become a swipe gesture, which has no release.
            if usage.usage == backUsage || usage.usage == forwardUsage {
                return pressed ? .swipe : nil
            }
            guard let code = mediaKeyTypes[usage.usage] else { return nil }
            return .media(code)
        default:
            return nil
        }
    }

    /// The key cap printed for a keyboard usage, or nil for one with no
    /// standard key behind it.
    static func keyName(forUsage usage: UInt32) -> String? { keys[usage]?.name }

    /// Consumer usages macOS knows as media keys, by their NX_KEYTYPE code.
    static func mediaKeyType(forUsage usage: UInt32) -> Int? { mediaKeyTypes[usage] }

    /// HID keyboard usage to macOS virtual key. Both describe the physical
    /// position of a key, so the table holds for every layout.
    private static let keys: [UInt32: (code: CGKeyCode, name: String)] = [
        0x04: (0, "A"), 0x05: (11, "B"), 0x06: (8, "C"), 0x07: (2, "D"), 0x08: (14, "E"),
        0x09: (3, "F"), 0x0A: (5, "G"), 0x0B: (4, "H"), 0x0C: (34, "I"), 0x0D: (38, "J"),
        0x0E: (40, "K"), 0x0F: (37, "L"), 0x10: (46, "M"), 0x11: (45, "N"), 0x12: (31, "O"),
        0x13: (35, "P"), 0x14: (12, "Q"), 0x15: (15, "R"), 0x16: (1, "S"), 0x17: (17, "T"),
        0x18: (32, "U"), 0x19: (9, "V"), 0x1A: (13, "W"), 0x1B: (7, "X"), 0x1C: (16, "Y"),
        0x1D: (6, "Z"),
        0x1E: (18, "1"), 0x1F: (19, "2"), 0x20: (20, "3"), 0x21: (21, "4"), 0x22: (23, "5"),
        0x23: (22, "6"), 0x24: (26, "7"), 0x25: (28, "8"), 0x26: (25, "9"), 0x27: (29, "0"),
        0x28: (36, "↩"), 0x29: (53, "esc"), 0x2A: (51, "⌫"), 0x2B: (48, "⇥"), 0x2C: (49, "␣"),
        0x2D: (27, "-"), 0x2E: (24, "="), 0x2F: (33, "["), 0x30: (30, "]"), 0x31: (42, "\\"),
        0x32: (42, "#"), 0x33: (41, ";"), 0x34: (39, "'"), 0x35: (50, "`"), 0x36: (43, ","),
        0x37: (47, "."), 0x38: (44, "/"),
        0x3A: (122, "F1"), 0x3B: (120, "F2"), 0x3C: (99, "F3"), 0x3D: (118, "F4"),
        0x3E: (96, "F5"), 0x3F: (97, "F6"), 0x40: (98, "F7"), 0x41: (100, "F8"),
        0x42: (101, "F9"), 0x43: (109, "F10"), 0x44: (103, "F11"), 0x45: (111, "F12"),
        // Print Screen, Scroll Lock and Pause reach the Mac as F13, F14 and F15.
        0x46: (105, "F13"), 0x47: (107, "F14"), 0x48: (113, "F15"), 0x49: (114, "Insert"),
        0x4A: (115, "Home"), 0x4B: (116, "Page Up"), 0x4C: (117, "⌦"), 0x4D: (119, "End"),
        0x4E: (121, "Page Down"), 0x4F: (124, "→"), 0x50: (123, "←"), 0x51: (125, "↓"), 0x52: (126, "↑"),
        // The numeric keypad: gaming and office mice like these on their extra buttons.
        0x53: (71, "Clear"), 0x54: (75, "Num /"), 0x55: (67, "Num *"), 0x56: (78, "Num -"),
        0x57: (69, "Num +"), 0x58: (76, "Num ⌤"), 0x59: (83, "Num 1"), 0x5A: (84, "Num 2"),
        0x5B: (85, "Num 3"), 0x5C: (86, "Num 4"), 0x5D: (87, "Num 5"), 0x5E: (88, "Num 6"),
        0x5F: (89, "Num 7"), 0x60: (91, "Num 8"), 0x61: (92, "Num 9"), 0x62: (82, "Num 0"),
        0x63: (65, "Num ."), 0x64: (10, "§"), 0x65: (110, "Menu"), 0x67: (81, "Num ="),
        0x68: (105, "F13"), 0x69: (107, "F14"), 0x6A: (113, "F15"), 0x6B: (106, "F16"),
        0x6C: (64, "F17"), 0x6D: (79, "F18"), 0x6E: (80, "F19"), 0x6F: (90, "F20"),
        0x87: (94, "/?"), 0x89: (93, "¥"), 0x90: (104, "かな"), 0x91: (102, "英数"),
    ]

    private static let mediaKeyTypes: [UInt32: Int] = [
        0x6F: 2, 0x70: 3,
        0xB0: 16, 0xB3: 19, 0xB4: 20, 0xB5: 17, 0xB6: 18, 0xCD: 16,
        0xE2: 7, 0xE9: 0, 0xEA: 1,
    ]

    // MARK: - Matching reports against Quartz events

    /// Pairs what the mouse reported with the event macOS made out of it.
    ///
    /// A keyboard event is swallowed only when the mouse sent the same signal,
    /// for a button that has a shortcut, at most 12 ms before or after. A real
    /// keyboard never gets here: its keys pass untouched while the mouse is in
    /// use, even when they are the very key the mouse button sends.
    struct Correlation {
        private struct Match {
            let signal: Signal
            let pressed: Bool
            let time: UInt64
        }

        static let tolerance: UInt64 = 12_000_000
        private static let capacity = 32
        private var pending: [Match] = []
        /// Signals the mouse is holding right now, counted per press, so the
        /// key repeats of a held button are swallowed too: repeats carry no
        /// report of their own.
        private var held: [Signal: Int] = [:]

        mutating func record(_ usage: Usage, pressed: Bool, time: UInt64) {
            guard let signal = MouseHIDSupport.signal(for: usage, pressed: pressed) else { return }
            if signal != .swipe {
                if pressed {
                    held[signal, default: 0] += 1
                } else {
                    release(signal)
                }
            }
            pending.removeAll { time > $0.time && time - $0.time > Self.tolerance }
            if pending.count == Self.capacity { pending.removeFirst() }
            pending.append(Match(signal: signal, pressed: pressed, time: time))
        }

        /// Takes back a press that turned out not to be ours (an app on the
        /// exception list), so its key reaches the app like any other.
        mutating func withdrawPress(of usage: Usage) {
            guard let signal = MouseHIDSupport.signal(for: usage, pressed: true) else { return }
            if let index = pending.lastIndex(where: { $0.signal == signal && $0.pressed }) {
                pending.remove(at: index)
            }
            if signal != .swipe { release(signal) }
        }

        /// The device went away with the button held.
        mutating func forget(_ usage: Usage) {
            guard let signal = MouseHIDSupport.signal(for: usage, pressed: false) else { return }
            release(signal)
        }

        private mutating func release(_ signal: Signal) {
            guard let count = held[signal] else { return }
            held[signal] = count > 1 ? count - 1 : nil
        }

        /// True when the Quartz event matches a report and must be swallowed.
        /// Each report swallows at most one event.
        mutating func consume(_ signal: Signal, pressed: Bool, isRepeat: Bool = false, time: UInt64) -> Bool {
            if let index = pending.firstIndex(where: {
                let delta = max(time, $0.time) - min(time, $0.time)
                return $0.signal == signal && $0.pressed == pressed && delta <= Self.tolerance
            }) {
                pending.remove(at: index)
                return true
            }
            return isRepeat && pressed && held[signal] != nil
        }
    }

    // MARK: - One clock for reports and events

    /// HID reports are stamped in mach ticks and Quartz events in nanoseconds
    /// (or ticks, on some Macs). Everything is compared in nanoseconds.
    enum Clock {
        static let timebase: (numer: UInt64, denom: UInt64) = {
            var info = mach_timebase_info_data_t()
            mach_timebase_info(&info)
            return (numer: UInt64(max(info.numer, 1)), denom: UInt64(max(info.denom, 1)))
        }()

        static func nanoseconds(fromTicks ticks: UInt64,
                                numer: UInt64 = timebase.numer,
                                denom: UInt64 = timebase.denom) -> UInt64 {
            if numer == denom { return ticks }
            let product = ticks.multipliedFullWidth(by: numer)
            guard product.high < denom else { return .max }
            return denom.dividingFullWidth(product).quotient
        }

        /// The documentation says a CGEvent timestamp is in nanoseconds, yet
        /// some Macs deliver mach ticks. Whichever reading lands nearer to now
        /// is the right one, so the 12 ms window means the same everywhere.
        static func eventNanoseconds(_ raw: UInt64, nowTicks: UInt64,
                                     numer: UInt64 = timebase.numer,
                                     denom: UInt64 = timebase.denom) -> UInt64 {
            let nowNanos = nanoseconds(fromTicks: nowTicks, numer: numer, denom: denom)
            guard raw != 0 else { return nowNanos }
            if numer == denom { return raw }
            return distance(raw, nowNanos) <= distance(raw, nowTicks)
                ? raw
                : nanoseconds(fromTicks: raw, numer: numer, denom: denom)
        }

        private static func distance(_ a: UInt64, _ b: UInt64) -> UInt64 { a > b ? a - b : b - a }
    }
}
