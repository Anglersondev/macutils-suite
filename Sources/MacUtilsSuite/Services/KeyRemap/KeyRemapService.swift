// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import ApplicationServices
import Combine
import CoreGraphics

/// Maps a key to a shortcut or action. Shortcut events are rewritten in
/// place where the keyboard's own presses enter, so everything after it (the
/// system's shortcuts, other apps, this app's other features) sees the new key
/// as if it had been pressed.
///
/// Nothing is installed while the feature is off or the list is empty. The tap
/// is served by the input thread, so typing never waits for this app's UI.
/// While one of this app's windows is in front the keys pass untouched: a rule
/// that turned out to be a mistake can always be fixed from Settings.
final class KeyRemapService: ObservableObject {
    static let shared = KeyRemapService()

    /// True while the tap is up and the rules actually apply.
    @Published private(set) var isRunning = false
    @Published private(set) var actionsNeedPostAccess = false

    // Guarded by `lock`: read by the tap callback on the input thread.
    private let lock = NSLock()
    private var table = KeyRemapSupport.Table()
    private var ownAppIsActive = false
    private var held = KeyRemapSupport.HeldKeys()
    private var pebbleHeld = KeyRemapSupport.HeldKeys()
    private let pebble = PebbleFunctionKey()
    private var tap: CFMachPort?

    private var runLoopSource: CFRunLoopSource?
    private var observers: [NSObjectProtocol] = []

    private init() {
        SessionActivity.shared.onChange { [weak self] _ in self?.syncWithPreferences() }
        let center = NotificationCenter.default
        observers.append(center.addObserver(forName: NSApplication.didBecomeActiveNotification,
                                            object: nil, queue: .main) { [weak self] _ in
            self?.setOwnAppActive(true)
            self?.syncWithPreferences()
        })
        observers.append(center.addObserver(forName: NSApplication.didResignActiveNotification,
                                            object: nil, queue: .main) { [weak self] _ in
            self?.setOwnAppActive(false)
        })
    }

    func syncWithPreferences() {
        let defaults = UserDefaults.standard
        let enabled = AppFeature.keyRemap.isAvailable && defaults.bool(forKey: DefaultsKey.keyRemapEnabled)
        let rules = enabled
            ? KeyRemapSupport.decode(defaults.dictionary(forKey: DefaultsKey.keyRemapRules) as? [String: String])
            : []
        let postBlocked = rules.contains { $0.target.requiresPostedEvents }
            && MouseHIDButtonService.keyPressesBlocked
        if actionsNeedPostAccess != postBlocked { actionsNeedPostAccess = postBlocked }
        let next = KeyRemapSupport.Table(rules: postBlocked
            ? rules.filter { !$0.target.requiresPostedEvents }
            : rules)
        let active = NSApp?.isActive ?? false
        lock.withLock {
            table = next
            ownAppIsActive = active
        }
        if SessionActivitySupport.tapShouldRun(featureWanted: !next.isEmpty,
                                               accessibilityGranted: AXIsProcessTrusted(),
                                               sessionIsActive: SessionActivity.shared.isActive) {
            start()
            let compatibleF4 = next.resolution(keyCode: PebbleFunctionKey.destination, modifiers: []) != nil
            let usePebble = isRunning && compatibleF4
                && defaults.bool(forKey: DefaultsKey.keyRemapPebbleF4)
                && MouseHIDButtonService.inputMonitoringGranted
            pebble.setEnabled(usePebble)
            if !usePebble { lock.withLock { pebbleHeld = .init() } }
        } else {
            stop()
        }
    }

    func suspend() {
        stop()
    }

    private func setOwnAppActive(_ active: Bool) {
        lock.withLock { ownAppIsActive = active }
    }

    private func start() {
        if let tap, CGEvent.tapIsEnabled(tap: tap) {
            if !isRunning { isRunning = true }
            return
        }
        stop()
        let mask = (CGEventMask(1) << CGEventType.keyDown.rawValue)
            | (CGEventMask(1) << CGEventType.keyUp.rawValue)
        guard let created = CGEvent.tapCreate(
            tap: .cghidEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: mask,
            callback: { _, type, event, userInfo in
                guard let userInfo else { return Unmanaged.passUnretained(event) }
                let service = Unmanaged<KeyRemapService>.fromOpaque(userInfo).takeUnretainedValue()
                return service.handle(type: type, event: event)
            },
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ), let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, created, 0) else {
            isRunning = false
            return
        }
        lock.withLock { tap = created }
        runLoopSource = source
        PointerTapRunLoop.add(source)
        CGEvent.tapEnable(tap: created, enable: true)
        isRunning = true
    }

    private func stop() {
        pebble.setEnabled(false)
        let current = lock.withLock { () -> CFMachPort? in
            let port = tap
            tap = nil
            held = KeyRemapSupport.HeldKeys()
            pebbleHeld = KeyRemapSupport.HeldKeys()
            return port
        }
        if let current {
            CGEvent.tapEnable(tap: current, enable: false)
        }
        if let runLoopSource {
            PointerTapRunLoop.remove(runLoopSource, invalidating: current)
        }
        runLoopSource = nil
        if isRunning { isRunning = false }
    }

    /// Input thread.
    private func handle(type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            let disabled = lock.withLock { tap }
            DispatchQueue.main.async { [weak self] in
                guard let self, let disabled, self.tap === disabled else { return }
                self.stop()
            }
            return Unmanaged.passUnretained(event)
        }
        // Keys this app types (a mouse button's shortcut, a snippet) are
        // already what they are meant to be.
        guard type == .keyDown || type == .keyUp, !OwnKeyEvent.isPosted(event) else {
            return Unmanaged.passUnretained(event)
        }
        // A side button that a mouse sends as a key belongs to its shortcut,
        // not to the keyboard: it is taken out here, before any rule sees it.
        if MouseHIDButtonService.shared.swallows(type: type, event: event) {
            return nil
        }

        let keyCode = event.getIntegerValueField(.keyboardEventKeycode)
        let modifiers = GlobalShortcutModifiers(cgFlags: event.flags)
        let down = type == .keyDown
        let repeating = event.getIntegerValueField(.keyboardEventAutorepeat) != 0
        let fromPebble = keyCode == PebbleFunctionKey.source
            && pebble.matches(event, down: down, repeat: repeating)
        let match = lock.withLock { () -> (resolution: KeyRemapSupport.Resolution, firstPress: Bool)? in
            if fromPebble {
                if down, !repeating { pebbleHeld = .init() }
                if let special = pebbleHeld.resolve(
                    keyCode: PebbleFunctionKey.destination, modifiers: [],
                    isDown: down, isRepeat: repeating,
                    acceptingNewPresses: !ownAppIsActive && modifiers.isEmpty, table: table
                ) { return special }
            }
            return held.resolve(keyCode: keyCode, modifiers: modifiers,
                                isDown: down, isRepeat: repeating,
                                acceptingNewPresses: !ownAppIsActive, table: table)
        }
        guard let match else { return Unmanaged.passUnretained(event) }
        switch match.resolution {
        case .rewrite(let target, let preservingModifiers):
            event.setIntegerValueField(.keyboardEventKeycode, value: target.keyCode)
            event.flags = KeyRemapSupport.flags(event.flags, for: target,
                                                preservingModifiers: preservingModifiers)
            return Unmanaged.passUnretained(event)
        case .perform(let action):
            if match.firstPress, !action.isDoNothing {
                // Return to WindowServer before running an action that may
                // speak to it again, activate an app, or open a window.
                DispatchQueue.main.async {
                    MouseButtonActionRunner.perform(action) {
                        MouseButtonActionRunner.post($0, userData: OwnKeyEvent.actionShortcutMarker)
                    }
                }
            }
            return nil
        }
    }
}
