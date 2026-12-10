// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import ApplicationServices
import CoreGraphics
import IOKit.hid

/// Gives mouse button shortcuts to the side buttons that never arrive as
/// mouse buttons: the ones a mouse sends as a media key, Back/Forward or a
/// keyboard shortcut. `MouseButtonShortcutService` stays the owner of the
/// feature (its switch, its mappings, its capture row); this is only the
/// second way a press can reach it.
///
/// Two pieces, both up only while such a button has a shortcut or Settings
/// is asking for a press: the HID monitor that knows the signal came from a
/// mouse, and a keyboard tap that swallows the key macOS made out of it, so
/// the button does its shortcut instead of what it did before. A real
/// keyboard is never touched.
final class MouseHIDButtonService {
    static let shared = MouseHIDButtonService()

    /// Marks the shortcut this service types, so its own tap does not mistake
    /// it for the key the mouse just sent when both happen to be the same key.
    static let postedShortcutMarker: Int64 = 0x4D555348

    private let monitor = MouseHIDMonitor()
    private var mappings: [MouseHIDSupport.Usage: MouseButtonAction] = [:]
    private var learning = false
    /// Guards `tap`: the callback reads it on the input thread.
    private let tapLock = NSLock()
    private var tap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var tapMask: CGEventMask = 0
    /// True while the HID monitor may hold a press to match, so the key
    /// remapper only asks when there is something to answer.
    private var monitoring = false

    /// Reading a mouse's keys is Input Monitoring's to allow.
    static var inputMonitoringGranted: Bool {
        IOHIDCheckAccess(kIOHIDRequestTypeListenEvent) == kIOHIDAccessTypeGranted
            || CGPreflightListenEventAccess()
    }

    /// macOS 27.3 moved "press keys for me" out of Accessibility into its own
    /// switch. Before that, Accessibility alone is the whole answer, so only
    /// from there on can a trusted app still be refused.
    static var keyPressesBlocked: Bool {
        let split = OperatingSystemVersion(majorVersion: 27, minorVersion: 3, patchVersion: 0)
        guard ProcessInfo.processInfo.isOperatingSystemAtLeast(split) else { return false }
        return AXIsProcessTrusted() && !CGPreflightPostEventAccess()
    }

    static func requestInputMonitoring() {
        guard !inputMonitoringGranted else { return }
        _ = CGRequestListenEventAccess()
    }

    private init() {
        monitor.onInput = { [weak self] usage, pressed in
            self?.handle(usage, pressed: pressed)
        }
    }

    /// Called by the owner with its current state. `active` is false whenever
    /// the feature is off, uninstalled, untrusted or its session is away.
    func sync(active: Bool, capturing: Bool, mappings all: [Int64: MouseButtonAction]) {
        var hid: [MouseHIDSupport.Usage: MouseButtonAction] = [:]
        if active {
            for (input, action) in all {
                if let usage = MouseHIDSupport.usage(for: input) { hid[usage] = action }
            }
        }
        mappings = hid
        learning = capturing
        monitor.setMapped(Set(hid.keys))
        monitor.setLearning(capturing)

        let wanted = (capturing || !hid.isEmpty) && Self.inputMonitoringGranted
        monitor.setAvailable(wanted)
        tapLock.withLock { monitoring = wanted }
        if wanted {
            startTap(mask: wantedMask())
        } else {
            stopTap()
        }
    }

    // MARK: - Presses

    private func handle(_ usage: MouseHIDSupport.Usage, pressed: Bool) {
        guard pressed, let input = MouseHIDSupport.input(for: usage) else { return }
        if learning {
            MouseButtonShortcutService.shared.reportHIDInput(input)
            return
        }
        guard let action = mappings[usage] else { return }
        let location = CGEvent(source: nil)?.location ?? .zero
        // An app on the exception list keeps its buttons, these included.
        guard !MouseAppExceptions.shared.excludesActionTarget(.buttonShortcuts, at: location) else {
            monitor.withdrawPress(of: usage)
            return
        }
        MouseButtonShortcutService.shared.perform(action, userData: Self.postedShortcutMarker)
    }

    // MARK: - Keyboard tap

    /// Key events only pass through this app for the kinds a mapped button
    /// can produce. With no keyboard-page mapping, typing never comes here.
    private func wantedMask() -> CGEventMask {
        var mask: CGEventMask = 0
        let pages = Set(mappings.keys.map(\.page))
        if learning || pages.contains(MouseHIDSupport.keyboardPage) {
            mask |= CGEventMask(1) << CGEventType.keyDown.rawValue
            mask |= CGEventMask(1) << CGEventType.keyUp.rawValue
        }
        if learning || pages.contains(MouseHIDSupport.consumerPage) {
            // 14 is the system-defined event media keys travel in, 31 the
            // swipe gesture Back and Forward become.
            mask |= CGEventMask(1) << 14
            mask |= CGEventMask(1) << 31
        }
        return mask
    }

    /// Served by the input thread, like every tap that stands in the way of
    /// typing: a key never waits for whatever the UI is doing.
    private func startTap(mask: CGEventMask) {
        if let tap, tapMask == mask, CGEvent.tapIsEnabled(tap: tap) { return }
        stopTap()
        guard mask != 0, AXIsProcessTrusted() else { return }
        guard let created = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: mask,
            callback: { _, type, event, userInfo in
                guard let userInfo else { return Unmanaged.passUnretained(event) }
                let service = Unmanaged<MouseHIDButtonService>.fromOpaque(userInfo).takeUnretainedValue()
                return service.handleTap(type: type, event: event)
            },
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ), let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, created, 0) else { return }
        tapLock.withLock { tap = created }
        tapMask = mask
        runLoopSource = source
        PointerTapRunLoop.add(source)
        CGEvent.tapEnable(tap: created, enable: true)
    }

    private func stopTap() {
        let current = tapLock.withLock { () -> CFMachPort? in
            let port = tap
            tap = nil
            return port
        }
        if let current {
            CGEvent.tapEnable(tap: current, enable: false)
        }
        if let runLoopSource {
            PointerTapRunLoop.remove(runLoopSource, invalidating: current)
        }
        runLoopSource = nil
        tapMask = 0
    }

    /// Input thread.
    private func handleTap(type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let current = tapLock.withLock({ tap }) {
                CGEvent.tapEnable(tap: current, enable: true)
            }
            return Unmanaged.passUnretained(event)
        }
        return swallows(type: type, event: event) ? nil : Unmanaged.passUnretained(event)
    }

    /// Whether this key event is the one macOS made out of a mouse button
    /// press. Each press answers yes once, so the key remapper, which sees
    /// keys earlier than this service's own tap, can ask first.
    func swallows(type: CGEventType, event: CGEvent) -> Bool {
        guard tapLock.withLock({ monitoring }) else { return false }
        if OwnKeyEvent.isPosted(event)
            || event.getIntegerValueField(.eventSourceUserData) == Self.postedShortcutMarker {
            return false
        }
        return monitor.shouldSuppress(type, event)
    }
}
