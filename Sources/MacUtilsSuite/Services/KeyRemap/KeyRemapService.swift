// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import ApplicationServices
import Combine
import CoreGraphics

/// Turns one key into another key or shortcut. The event is rewritten in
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

    // Guarded by `lock`: read by the tap callback on the input thread.
    private let lock = NSLock()
    private var table = KeyRemapSupport.Table()
    private var ownAppIsActive = false
    /// Keys whose press was rewritten, so the release is rewritten the same
    /// way even if the modifiers or the rules changed while it was held.
    private var held: [Int64: KeyRemapSupport.Resolution] = [:]
    private var tap: CFMachPort?

    private var runLoopSource: CFRunLoopSource?
    private var observers: [NSObjectProtocol] = []

    private init() {
        SessionActivity.shared.onChange { [weak self] _ in self?.syncWithPreferences() }
        let center = NotificationCenter.default
        observers.append(center.addObserver(forName: NSApplication.didBecomeActiveNotification,
                                            object: nil, queue: .main) { [weak self] _ in
            self?.setOwnAppActive(true)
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
        let next = KeyRemapSupport.Table(rules: rules)
        let active = NSApp?.isActive ?? false
        lock.withLock {
            table = next
            ownAppIsActive = active
        }
        if SessionActivitySupport.tapShouldRun(featureWanted: !next.isEmpty,
                                               accessibilityGranted: AXIsProcessTrusted(),
                                               sessionIsActive: SessionActivity.shared.isActive) {
            start()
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
        let current = lock.withLock { () -> CFMachPort? in
            let port = tap
            tap = nil
            held.removeAll()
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
            if let current = lock.withLock({ tap }), SessionActivity.shared.isActive, AXIsProcessTrusted() {
                CGEvent.tapEnable(tap: current, enable: true)
            } else {
                DispatchQueue.main.async { [weak self] in self?.syncWithPreferences() }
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
        let resolution: KeyRemapSupport.Resolution? = lock.withLock {
            if type == .keyUp {
                return held.removeValue(forKey: keyCode)
            }
            guard !ownAppIsActive else { return nil }
            if let current = held[keyCode] { return current }
            let modifiers = GlobalShortcutModifiers(cgFlags: event.flags)
            guard let found = table.resolution(keyCode: keyCode, modifiers: modifiers) else { return nil }
            held[keyCode] = found
            return found
        }
        guard let resolution else { return Unmanaged.passUnretained(event) }
        event.setIntegerValueField(.keyboardEventKeycode, value: resolution.keyCode)
        event.flags = KeyRemapSupport.flags(event.flags, applying: resolution)
        return Unmanaged.passUnretained(event)
    }
}
