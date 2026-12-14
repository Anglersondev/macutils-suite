// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Carbon.HIToolbox
import CoreGraphics

enum KeyRemapActionTests {
    static func run(_ suite: TestSuite) {
        let f4 = GlobalShortcut(keyCode: Int64(kVK_F4), modifiers: [])
        let f5 = GlobalShortcut(keyCode: Int64(kVK_F5), modifiers: [])
        let forwardDelete = GlobalShortcut(keyCode: Int64(kVK_ForwardDelete), modifiers: [])
        let action: MouseButtonAction = .system(.missionControl)
        suite.expect(!KeyRemapRule(source: .key(f4), target: action).needsPostAccess
                     && KeyRemapRule(source: .key(f4), target: .system(.screenshotArea)).needsPostAccess,
                     "Mission Control opens the macOS launcher without requiring event-posting permission")
        let stored = [
            f4.storageValue: action.storageValue,
            f5.storageValue: forwardDelete.storageValue,
            forwardDelete.storageValue: f5.storageValue,
        ]
        let rules = KeyRemapSupport.decode(stored)
        suite.expect(KeyRemapSupport.encode(rules) == stored,
                     "round-trips system actions and both directions of an existing bare Forward Delete remap")
        suite.expect(KeyRemapSupport.decode([
            f4.storageValue: "system:invented",
            f5.storageValue: f5.storageValue,
        ]).isEmpty, "ignores invalid actions and identity remaps")

        let mediaRule = KeyRemapSupport.decode(["media:16": action.storageValue])
        suite.expect(KeyRemapSupport.encode(mediaRule) == ["media:16": action.storageValue]
                     && KeyRemapSupport.Table(rules: mediaRule).media[16] == action,
                     "a system media control can be assigned and restored without changing regular shortcuts")
        suite.expect(KeyRemapSource(storageValue: "media:-1") == nil
                     && KeyRemapSource(storageValue: "media:256") == nil,
                     "malformed media source codes are ignored")
        suite.expect(KeyRemapRule(source: .media(16), target: .shortcut(f5)).needsPostAccess
                     && !KeyRemapRule(source: .key(f4), target: .shortcut(f5)).needsPostAccess,
                     "rewriting an existing press works without the post access a media-to-key rule requires")
        let search = MouseHIDSupport.Usage(page: MouseHIDSupport.consumerPage, usage: 0x221)
        let keyboardRow = [
            "hid:12:545": action.storageValue,
            "hid:65292:9": MouseButtonAction.shortcut(f5).storageValue,
            "media:16": action.storageValue,
        ]
        let specialRules = KeyRemapSupport.decode(keyboardRow)
        let specialTable = KeyRemapSupport.Table(rules: specialRules)
        suite.expect(KeyRemapSupport.encode(specialRules) == keyboardRow
                     && specialTable.hid[search] == action
                     && specialTable.media[16] == action,
                     "Logitech Search and vendor controls save without replacing standard media controls")
        suite.expect(KeyRemapRule(source: .hid(search), target: .shortcut(f5)).needsPostAccess,
                     "a Logitech HID control needs posting permission to emit a shortcut")
        suite.expect(KeyRemapSource(storageValue: "hid:7:4") == nil
                     && KeyRemapSource(storageValue: "hid:12:205") == nil
                     && KeyRemapSource(storageValue: "hid:65292:65535") == nil,
                     "rejects typed keys, duplicated media signals and vendor data outside the action range")
        let table = KeyRemapSupport.Table(rules: rules)
        let pebbleReport = MouseHIDSupport.Usage(page: 7, usage: 0x44)
        let desktopKey = MouseHIDSupport.Signal.key(Int64(kVK_F11))
        var pebble = MouseHIDSupport.Correlation()
        suite.expect(!pebble.consume(desktopKey, pressed: true, time: 100_000_000),
                     "an F11 with no matching keyboard report passes through")
        pebble.record(pebbleReport, pressed: true, time: 110_000_000)
        suite.expect(pebble.consume(desktopKey, pressed: true, time: 111_000_000)
                     && !pebble.consume(desktopKey, pressed: true, time: 112_000_000),
                     "the Pebble desktop report matches and is used by one Quartz F11 press")
        pebble.record(pebbleReport, pressed: false, time: 150_000_000)
        suite.expect(pebble.consume(desktopKey, pressed: false, time: 151_000_000),
                     "the matching release can close the held F4 rule")

        suite.expect(table.resolution(keyCode: f4.keyCode, modifiers: .command) == nil,
                     "a bare key action does not take over Command plus that key")
        suite.expect(table.resolution(keyCode: f5.keyCode, modifiers: .shift)
                     == .rewrite(forwardDelete, preservingModifiers: true),
                     "legacy key replacements still follow held modifiers")
        suite.expect(table.resolution(keyCode: forwardDelete.keyCode, modifiers: [])
                     == .rewrite(f5, preservingModifiers: true),
                     "Forward Delete is also recognized as an input")
        suite.expect(KeyRemapSupport.flags([.maskShift, .maskNumericPad], for: forwardDelete,
                                          preservingModifiers: true) == [.maskShift, .maskSecondaryFn],
                     "a Forward Delete destination has native function flags and keeps Shift")

        var held = KeyRemapSupport.HeldKeys()
        let down = held.resolve(keyCode: f4.keyCode, modifiers: [], isDown: true,
                                isRepeat: false, acceptingNewPresses: true, table: table)
        let repeatPress = held.resolve(keyCode: f4.keyCode, modifiers: [], isDown: true,
                                       isRepeat: true, acceptingNewPresses: false, table: table)
        let release = held.resolve(keyCode: f4.keyCode, modifiers: .shift, isDown: false,
                                   isRepeat: false, acceptingNewPresses: false, table: .init())
        suite.expect(down?.resolution == .perform(action) && down?.firstPress == true,
                     "a fresh remap calls the shared action")
        suite.expect(repeatPress?.resolution == .perform(action) && repeatPress?.firstPress == false,
                     "a held action key never runs twice, even if Settings comes forward")
        suite.expect(release?.resolution == .perform(action) && release?.firstPress == false,
                     "the matching release remains consumed after focus, modifier and rule changes")
        suite.expect(held.resolve(keyCode: f4.keyCode, modifiers: [], isDown: true,
                                  isRepeat: true, acceptingNewPresses: true, table: table) == nil,
                     "a press already held when its action was enabled never triggers it")
    }
}
