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
    private var editingInFront = false
    private var usePebbleDesktop = false
    private var pebbleSearchAction: MouseButtonAction?
    private var canReplayDesktop = false
    private var held = KeyRemapSupport.HeldKeys()
    private var pebbleHeld = KeyRemapSupport.HeldKeys()
    private var mediaHeld = Set<Int>()
    private var specialCapture: ((KeyRemapSource) -> Void)?
    private var capturedKey: (code: Int64, source: KeyRemapSource)?
    private var capturedMediaCode: Int?
    private static let mediaEventType: UInt32 = 14
    private let logitech = LogitechSpecialKeys()
    private var tap: CFMachPort?

    private var runLoopSource: CFRunLoopSource?
    private var observers: [NSObjectProtocol] = []

    private init() {
        logitech.onSpecialPress = { [weak self] usage, isPebble in
            self?.handleHID(usage: usage, isPebble: isPebble) ?? false
        }
        SessionActivity.shared.onChange { [weak self] _ in self?.syncWithPreferences() }
        let center = NotificationCenter.default
        observers.append(center.addObserver(forName: NSApplication.didBecomeActiveNotification,
                                            object: nil, queue: .main) { [weak self] _ in
            self?.syncWithPreferences()
        })
        observers.append(center.addObserver(forName: NSApplication.didResignActiveNotification,
                                            object: nil, queue: .main) { [weak self] _ in
            self?.lock.withLock { self?.editingInFront = false }
            self?.endSpecialCapture()
        })
        for name in [NSWindow.didBecomeKeyNotification, NSWindow.didResignKeyNotification] {
            observers.append(center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                // Read keyWindow after AppKit has finished changing it.
                DispatchQueue.main.async { self?.updateEditingState() }
            })
        }
    }

    private var isEditingInFront: Bool {
        NSApp?.isActive == true && NSApp?.keyWindow != nil
    }

    private func updateEditingState() {
        let editing = isEditingInFront
        lock.withLock { editingInFront = editing }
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
        let allowPebble = defaults.bool(forKey: DefaultsKey.keyRemapPebbleF4)
        let searchAction: MouseButtonAction?
        switch next.resolution(keyCode: LogitechSpecialKeys.pebbleSearchKey, modifiers: []) {
        case .perform(let target): searchAction = target
        case .rewrite(let shortcut, _) where canPost: searchAction = .shortcut(shortcut)
        default: searchAction = nil
        }
        let monitorGranted = enabled && sessionActive && MouseHIDButtonService.inputMonitoringGranted
        let (learning, needsLogitech) = lock.withLock {
            table = next
            editingInFront = editing
            if !enabled || !sessionActive {
                specialCapture = nil
                capturedKey = nil
                capturedMediaCode = nil
            }
            let learning = specialCapture != nil
            usePebbleDesktop = monitorGranted && allowPebble && (learning
                || next.resolution(keyCode: LogitechSpecialKeys.pebbleDesktopKey, modifiers: []) != nil)
            canReplayDesktop = usePebbleDesktop && canPost
            pebbleSearchAction = allowPebble ? searchAction : nil
            if !usePebbleDesktop { pebbleHeld = .init() }
            return (learning, monitorGranted
                && (usePebbleDesktop || pebbleSearchAction != nil || learning || !next.hid.isEmpty))
        }
        if SessionActivitySupport.tapShouldRun(featureWanted: !next.isEmpty || learning,
                                               accessibilityGranted: AXIsProcessTrusted(),
                                               sessionIsActive: sessionActive) {
            start()
            logitech.setEnabled(isRunning && needsLogitech)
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
            | (CGEventMask(1) << LogitechSpecialKeys.swipeEventType)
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
        logitech.setEnabled(false)
        let current = lock.withLock { () -> CFMachPort? in
            let port = tap
            tap = nil
            held = KeyRemapSupport.HeldKeys()
            pebbleHeld = KeyRemapSupport.HeldKeys()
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
            let disabled = lock.withLock { tap }
            DispatchQueue.main.async { [weak self] in
                guard let self, let disabled, self.tap === disabled else { return }
                self.suspend()
            }
            return Unmanaged.passUnretained(event)
        }
        // Keys this app types (a mouse button's shortcut, a snippet) are
        // already what they are meant to be.
        guard !LogitechSpecialKeys.isReplayed(event), !OwnKeyEvent.isPosted(event) else {
            return Unmanaged.passUnretained(event)
        }
        // A side button that a mouse sends as a key belongs to its shortcut,
        // not to the keyboard: it is taken out here, before any rule sees it.
        if MouseHIDButtonService.shared.swallows(type: type, event: event) {
            return nil
        }

        if type.rawValue == Self.mediaEventType { return handleMedia(event) }
        if type.rawValue == LogitechSpecialKeys.swipeEventType, logitech.swallowsSwipe(event) { return nil }
        guard type == .keyDown || type == .keyUp else { return Unmanaged.passUnretained(event) }

        let code = event.getIntegerValueField(.keyboardEventKeycode)
        let down = type == .keyDown
        let repeating = event.getIntegerValueField(.keyboardEventAutorepeat) != 0
        if code == LogitechSpecialKeys.pebbleDesktopQuartz,
           lock.withLock({ canReplayDesktop && (!editingInFront || specialCapture != nil) }),
           logitech.deferDesktopCandidate(event, resolve: { [weak self] copy in
               guard let self else { return copy }
               return handleKey(copy, code: code, down: down, repeating: repeating) ? nil : copy
           }) {
            return nil
        }
        return handleKey(event, code: code, down: down, repeating: repeating)
            ? nil : Unmanaged.passUnretained(event)
    }

    /// Returns true when the original Quartz event should be consumed.
    private func handleKey(_ event: CGEvent, code: Int64, down: Bool, repeating: Bool) -> Bool {
        let modifiers = GlobalShortcutModifiers(cgFlags: event.flags)
        let desktop = code == LogitechSpecialKeys.pebbleDesktopQuartz
            && lock.withLock { usePebbleDesktop }
            && logitech.desktopMatches(event, down: down, repeating: repeating)
        let source = KeyRemapSource.key(GlobalShortcut(
            keyCode: desktop ? LogitechSpecialKeys.pebbleDesktopKey : code,
            modifiers: desktop ? [] : modifiers))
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
               capturedKey == nil, capturedMediaCode == nil {
                capturedKey = (code, source)
                return true
            }
            if desktop {
                if down, !repeating { pebbleHeld = .init() }
                match = pebbleHeld.resolve(
                    keyCode: LogitechSpecialKeys.pebbleDesktopKey, modifiers: [],
                    isDown: down, isRepeat: repeating,
                    acceptingNewPresses: !editingInFront && modifiers.isEmpty, table: table)
                if match != nil { return false }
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

    private func handleHID(usage: MouseHIDSupport.Usage, isPebble: Bool) -> Bool {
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
            if let mapped = table.hid[usage] { return mapped }
            guard isPebble, usage == LogitechSpecialKeys.pebbleSearchUsage else { return nil }
            return pebbleSearchAction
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
