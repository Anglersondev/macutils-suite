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
        let f11 = GlobalShortcut(keyCode: Int64(kVK_F11), modifiers: [])
        let f8 = GlobalShortcut(keyCode: Int64(kVK_F8), modifiers: [])
        let emoji = MouseHIDSupport.Usage(page: MouseHIDSupport.consumerPage, usage: 0x29D)
        let detectedTable = KeyRemapSupport.Table(rules: [
            .init(source: .key(f11), target: action),
            .init(source: .key(f8), target: .shortcut(f5)),
        ])
        suite.expect(detectedTable.resolution(keyCode: f11.keyCode, modifiers: []) == .perform(action)
                     && detectedTable.resolution(keyCode: f4.keyCode, modifiers: []) == nil,
                     "Desktop arriving as F11 follows the recorded signal without a model alias")
        suite.expect(detectedTable.resolution(keyCode: f8.keyCode,
                                              modifiers: .init(cgFlags: .maskSecondaryFn))
                     == .rewrite(f5, preservingModifiers: true) && detectedTable.hid[emoji] == nil,
                     "Fn-F8 reported as F8 follows the F8 rule and leaves the separate emoji signal alone")

        var heldHID = KeyRemapSupport.HeldHIDKeys()
        let first = heldHID.update(device: 1, usage: search, pressed: true)
        let duplicate = heldHID.update(device: 2, usage: search, pressed: true)
        _ = heldHID.update(device: 1, usage: search, pressed: false)
        let stillHeld = heldHID.update(device: 2, usage: search, pressed: true)
        heldHID.remove(device: 2)
        let nextPress = heldHID.update(device: 1, usage: search, pressed: true)
        suite.expect(first && !duplicate && !stillHeld && nextPress,
                     "duplicate HID collections fire one Search action and disconnect clears held state")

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

        let recoveryTable = KeyRemapSupport.Table(rules: [.init(source: .key(f11), target: action)])
        let original = held.resolve(keyCode: f11.keyCode, modifiers: [], isDown: true,
                                    isRepeat: false, acceptingNewPresses: true, table: recoveryTable)
        let afterLostRelease = held.resolve(keyCode: f11.keyCode, modifiers: [], isDown: true,
                                            isRepeat: false, acceptingNewPresses: true, table: recoveryTable)
        suite.expect(original?.firstPress == true && afterLostRelease?.firstPress == true
                     && afterLostRelease?.resolution == .perform(action),
                     "a new F11 press still opens Mission Control when its previous release was lost")
    }
}
