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
/// Rules pause while Settings has focus so a rule can always be edited.
final class KeyRemapService: ObservableObject {
    static let shared = KeyRemapService()

    /// True while the tap is up, including during capture and the Settings pause.
    @Published private(set) var isRunning = false
    @Published private(set) var isPausedForSettings = false
    @Published private(set) var actionsNeedPostAccess = false

    // Guarded by `lock`: read by the tap callback on the input thread.
    private let lock = NSLock()
    private var table = KeyRemapSupport.Table()
    private var editingInFront = false
    private var held = KeyRemapSupport.HeldKeys()
    private var mediaHeld = Set<Int>()
    private var specialCapture: ((KeyRemapSource) -> Void)?
    private var capturedKey: (code: Int64, source: KeyRemapSource)?
    private var capturedMediaCode: Int?
    private static let mediaEventType: UInt32 = 14
    private let specialKeys = KeyboardSpecialKeys()
    private var tap: CFMachPort?

    private var runLoopSource: CFRunLoopSource?
    private var observers: [NSObjectProtocol] = []

    private init() {
        specialKeys.onSpecialPress = { [weak self] usage in
            self?.handleHID(usage: usage) ?? false
        }
        SessionActivity.shared.onChange { [weak self] _ in self?.syncWithPreferences() }
        let center = NotificationCenter.default
        observers.append(center.addObserver(forName: NSApplication.didBecomeActiveNotification,
                                            object: nil, queue: .main) { [weak self] _ in
            self?.syncWithPreferences()
        })
        observers.append(center.addObserver(forName: NSApplication.didResignActiveNotification,
                                            object: nil, queue: .main) { [weak self] _ in
            self?.setEditingState(false)
            self?.endSpecialCapture()
        })
        for name in [NSWindow.didBecomeKeyNotification, NSWindow.didResignKeyNotification] {
            observers.append(center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                // Read keyWindow after AppKit has finished changing it.
                DispatchQueue.main.async {
                    guard let self else { return }
                    self.setEditingState(self.isEditingInFront)
                }
            })
        }
    }

    private var isEditingInFront: Bool {
        guard NSApp?.isActive == true, let window = NSApp?.keyWindow else { return false }
        return window is SettingsWindow || window.sheetParent is SettingsWindow
    }

    private func setEditingState(_ editing: Bool) {
        lock.withLock { editingInFront = editing }
        if isPausedForSettings != editing { isPausedForSettings = editing }
    }

    func syncWithPreferences() {
        let defaults = UserDefaults.standard
        let enabled = AppFeature.keyRemap.isAvailable && defaults.bool(forKey: DefaultsKey.keyRemapEnabled)
        let rules = enabled
            ? KeyRemapSupport.decode(defaults.dictionary(forKey: DefaultsKey.keyRemapRules) as? [String: String])
            : []
        let canPost = !MouseHIDButtonService.keyPressesBlocked
        let postBlocked = rules.contains(where: \.needsPostAccess) && !canPost
        if actionsNeedPostAccess != postBlocked { actionsNeedPostAccess = postBlocked }
        let next = KeyRemapSupport.Table(rules: postBlocked
            ? rules.filter { !$0.needsPostAccess }
            : rules)
        let sessionActive = SessionActivity.shared.isActive
        let editing = isEditingInFront
        let learning = lock.withLock {
            table = next
            editingInFront = editing
            if !enabled || !sessionActive {
                specialCapture = nil
                capturedKey = nil
                capturedMediaCode = nil
            }
            return specialCapture != nil
        }
        if isPausedForSettings != editing { isPausedForSettings = editing }
        if SessionActivitySupport.tapShouldRun(featureWanted: !next.isEmpty || learning,
                                               accessibilityGranted: AXIsProcessTrusted(),
                                               sessionIsActive: sessionActive) {
            start()
            specialKeys.setEnabled(isRunning && (learning || !next.hid.isEmpty)
                                   && MouseHIDButtonService.inputMonitoringGranted)
        } else {
            stop()
        }
    }

    @discardableResult
    func beginSpecialCapture(_ handler: @escaping (KeyRemapSource) -> Void) -> Bool {
        guard AppFeature.keyRemap.isAvailable, SessionActivity.shared.isActive, AXIsProcessTrusted() else {
            return false
        }
        lock.withLock { specialCapture = handler }
        syncWithPreferences()
        if !isRunning { lock.withLock { specialCapture = nil } }
        return isRunning
    }

    func endSpecialCapture() {
        let wasLearning = lock.withLock {
            guard specialCapture != nil else { return false }
            specialCapture = nil
            return true
        }
        if wasLearning { syncWithPreferences() }
    }

    func suspend() {
        lock.withLock { specialCapture = nil }
        stop()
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
            | (CGEventMask(1) << KeyboardSpecialKeys.swipeEventType)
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
        specialKeys.setEnabled(false)
        let current = lock.withLock { () -> CFMachPort? in
            let port = tap
            tap = nil
            held = KeyRemapSupport.HeldKeys()
            mediaHeld.removeAll()
            capturedKey = nil
            capturedMediaCode = nil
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
            recoverDisabledTap()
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
        if type.rawValue == KeyboardSpecialKeys.swipeEventType, specialKeys.swallowsSwipe(event) { return nil }
        guard type == .keyDown || type == .keyUp else { return Unmanaged.passUnretained(event) }

        let code = event.getIntegerValueField(.keyboardEventKeycode)
        let down = type == .keyDown
        let repeating = event.getIntegerValueField(.keyboardEventAutorepeat) != 0
        return handleKey(event, code: code, down: down, repeating: repeating)
            ? nil : Unmanaged.passUnretained(event)
    }

    /// Input thread. macOS switches a tap off after one slow answer, which a
    /// wake or a busy Mac is enough to cause, and leaves it off. A tap that is
    /// still wanted goes back on here; without this every remap stayed off
    /// until the app came to the front again. One that may no longer run is
    /// taken down, so a revoked permission never holds the keyboard.
    private func recoverDisabledTap() {
        let (port, wanted) = lock.withLock { () -> (CFMachPort?, Bool) in
            // A release can be lost while the tap is off. Kept, it would
            // swallow the next press of that media key without its action.
            mediaHeld.removeAll()
            return (tap, !table.isEmpty || specialCapture != nil)
        }
        let shouldRun = SessionActivitySupport.tapShouldRun(featureWanted: wanted,
                                                            accessibilityGranted: AXIsProcessTrusted(),
                                                            sessionIsActive: SessionActivity.shared.isActive)
        switch SessionActivitySupport.disabledTapRecovery(tapHeld: port != nil, tapShouldRun: shouldRun) {
        case .rearm:
            if let port { CGEvent.tapEnable(tap: port, enable: true) }
        case .tearDown:
            DispatchQueue.main.async { [weak self] in
                guard let self, let port, self.lock.withLock({ self.tap === port }) else { return }
                self.suspend()
                self.syncWithPreferences()
            }
        case .leaveStopped:
            break
        }
    }

    /// Returns true when the original Quartz event should be consumed.
    private func handleKey(_ event: CGEvent, code: Int64, down: Bool, repeating: Bool) -> Bool {
        let modifiers = GlobalShortcutModifiers(cgFlags: event.flags)
        let shortcut = GlobalShortcut(keyCode: code, modifiers: modifiers)
        var learned: (source: KeyRemapSource, handler: (KeyRemapSource) -> Void)?
        var match: (resolution: KeyRemapSupport.Resolution, firstPress: Bool)?
        let captured = lock.withLock {
            guard tap != nil else { return false }
            if let capture = capturedKey, capture.code == code {
                if !down {
                    capturedKey = nil
                    if let handler = specialCapture { learned = (capture.source, handler) }
                    specialCapture = nil
                }
                return true
            }
            if editingInFront, specialCapture != nil, down, !repeating,
               shortcut.hasUsableKeyCode, capturedKey == nil, capturedMediaCode == nil {
                capturedKey = (code, .key(shortcut))
                return true
            }
            match = held.resolve(keyCode: code, modifiers: modifiers,
                                 isDown: down, isRepeat: repeating,
                                 acceptingNewPresses: !editingInFront, table: table)
            return false
        }
        if let learned { completeCapture(learned.source, handler: learned.handler) }
        if captured { return true }
        guard let match else { return false }
        switch match.resolution {
        case .rewrite(let target, let preservingModifiers):
            event.setIntegerValueField(.keyboardEventKeycode, value: target.keyCode)
            event.flags = KeyRemapSupport.flags(event.flags, for: target,
                                                preservingModifiers: preservingModifiers)
            return false
        case .perform(let action):
            if match.firstPress { Self.perform(action) }
            return true
        }
    }

    private func handleMedia(_ event: CGEvent) -> Unmanaged<CGEvent>? {
        guard let signal = MouseHIDMonitor.mediaKey(event), (0...255).contains(signal.code) else {
            return Unmanaged.passUnretained(event)
        }
        let code = signal.code
        let modifiers = GlobalShortcutModifiers(cgFlags: event.flags)
        var learned: ((KeyRemapSource) -> Void)?
        var action: MouseButtonAction?
        let consumed = lock.withLock {
            if capturedMediaCode == code {
                if !signal.pressed {
                    capturedMediaCode = nil
                    learned = specialCapture
                    specialCapture = nil
                }
                return true
            }
            if editingInFront, specialCapture != nil, capturedKey == nil, capturedMediaCode == nil,
               signal.pressed, !signal.isRepeat, modifiers.isEmpty {
                capturedMediaCode = code
                return true
            }
            if !signal.pressed { return mediaHeld.remove(code) != nil }
            if mediaHeld.contains(code) { return true }
            guard !editingInFront, modifiers.isEmpty, !signal.isRepeat,
                  let target = table.media[code] else { return false }
            mediaHeld.insert(code)
            action = target
            return true
        }
        if let learned {
            completeCapture(.media(code), handler: learned)
        } else if let action {
            Self.perform(action)
        }
        return consumed ? nil : Unmanaged.passUnretained(event)
    }

    private func handleHID(usage: MouseHIDSupport.Usage) -> Bool {
        var learned: ((KeyRemapSource) -> Void)?
        let action: MouseButtonAction? = lock.withLock {
            guard tap != nil else { return nil }
            if editingInFront {
                if capturedKey == nil, capturedMediaCode == nil {
                    learned = specialCapture
                    specialCapture = nil
                }
                return nil
            }
            return table.hid[usage]
        }
        if let learned {
            completeCapture(.hid(usage), handler: learned)
        } else if let action {
            Self.perform(action)
        }
        return learned != nil || action != nil
    }

    private func completeCapture(_ source: KeyRemapSource, handler: @escaping (KeyRemapSource) -> Void) {
        DispatchQueue.main.async { [weak self] in
            handler(source)
            self?.syncWithPreferences()
        }
    }

    private static func perform(_ action: MouseButtonAction) {
        guard !action.isDoNothing else { return }
        DispatchQueue.main.async {
            MouseButtonActionRunner.perform(action) {
                MouseButtonActionRunner.post($0, userData: OwnKeyEvent.actionShortcutMarker)
            }
        }
    }
}
