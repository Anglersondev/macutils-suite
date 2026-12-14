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
    private var mediaHeld = Set<Int>()
    private var mediaCapture: ((Int) -> Void)?
    private var learningCode: Int?
    private static let mediaEventType: UInt32 = 14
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
            self?.endMediaCapture()
        })
    }

    func syncWithPreferences() {
        let defaults = UserDefaults.standard
        let enabled = AppFeature.keyRemap.isAvailable && defaults.bool(forKey: DefaultsKey.keyRemapEnabled)
        let rules = enabled
            ? KeyRemapSupport.decode(defaults.dictionary(forKey: DefaultsKey.keyRemapRules) as? [String: String])
            : []
        let postBlocked = rules.contains(where: \.needsPostAccess)
            && MouseHIDButtonService.keyPressesBlocked
        if actionsNeedPostAccess != postBlocked { actionsNeedPostAccess = postBlocked }
        let next = KeyRemapSupport.Table(rules: postBlocked
            ? rules.filter { !$0.needsPostAccess }
            : rules)
        let active = NSApp?.isActive ?? false
        let learningMedia = lock.withLock {
            table = next
            ownAppIsActive = active
            if !enabled || !SessionActivity.shared.isActive {
                mediaCapture = nil
                learningCode = nil
            }
            return mediaCapture != nil
        }
        if SessionActivitySupport.tapShouldRun(featureWanted: !next.isEmpty || learningMedia,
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

    @discardableResult
    func beginMediaCapture(_ handler: @escaping (Int) -> Void) -> Bool {
        guard AppFeature.keyRemap.isAvailable, SessionActivity.shared.isActive, AXIsProcessTrusted() else {
            return false
        }
        lock.withLock { mediaCapture = handler; learningCode = nil }
        syncWithPreferences()
        if !isRunning { lock.withLock { mediaCapture = nil } }
        return isRunning
    }

    func endMediaCapture() {
        let wasLearning = lock.withLock {
            guard mediaCapture != nil else { return false }
            mediaCapture = nil
            learningCode = nil
            return true
        }
        if wasLearning { syncWithPreferences() }
    }

    func suspend() {
        lock.withLock { mediaCapture = nil; learningCode = nil }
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
            | (CGEventMask(1) << Self.mediaEventType)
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
            mediaHeld.removeAll()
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
                self.suspend()
            }
            return Unmanaged.passUnretained(event)
        }
        // Keys this app types (a mouse button's shortcut, a snippet) are
        // already what they are meant to be.
        guard !OwnKeyEvent.isPosted(event) else {
            return Unmanaged.passUnretained(event)
        }
        // A side button that a mouse sends as a key belongs to its shortcut,
        // not to the keyboard: it is taken out here, before any rule sees it.
        if MouseHIDButtonService.shared.swallows(type: type, event: event) {
            return nil
        }

        if type.rawValue == Self.mediaEventType { return handleMedia(event) }
        guard type == .keyDown || type == .keyUp else { return Unmanaged.passUnretained(event) }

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
                Self.perform(action)
            }
            return nil
        }
    }

    private func handleMedia(_ event: CGEvent) -> Unmanaged<CGEvent>? {
        guard let signal = MouseHIDMonitor.mediaKey(event), (0...255).contains(signal.code) else {
            return Unmanaged.passUnretained(event)
        }
        let code = signal.code
        let modifiers = GlobalShortcutModifiers(cgFlags: event.flags)
        var learned: ((Int) -> Void)?
        var action: MouseButtonAction?
        let consumed = lock.withLock {
            if let mediaCapture, ownAppIsActive, modifiers.isEmpty {
                if signal.pressed, !signal.isRepeat, learningCode == nil { learningCode = code }
                if learningCode == code {
                    if !signal.pressed {
                        learned = mediaCapture
                        self.mediaCapture = nil
                        learningCode = nil
                    }
                    return true
                }
            }
            if !signal.pressed { return mediaHeld.remove(code) != nil }
            if mediaHeld.contains(code) { return true }
            guard !ownAppIsActive, modifiers.isEmpty, !signal.isRepeat,
                  let target = table.media[code] else { return false }
            mediaHeld.insert(code)
            action = target
            return true
        }
        if let learned {
            DispatchQueue.main.async { [weak self] in
                learned(code)
                self?.syncWithPreferences()
            }
        } else if let action, !action.isDoNothing {
            Self.perform(action)
        }
        return consumed ? nil : Unmanaged.passUnretained(event)
    }

    private static func perform(_ action: MouseButtonAction) {
        DispatchQueue.main.async {
            MouseButtonActionRunner.perform(action) {
                MouseButtonActionRunner.post($0, userData: OwnKeyEvent.actionShortcutMarker)
            }
        }
    }
}
