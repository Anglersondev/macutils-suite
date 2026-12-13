// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import SwiftUI

/// Break reminders: after a stretch of use, a quiet card (or a full-screen
/// pause with a countdown) asks for a short break. Time away from the
/// keyboard and mouse already counts as a break, so the count starts over.
///
/// Light by design: one coarse timer that looks every 30 seconds with a wide
/// tolerance, so macOS can group its wake-ups; nothing at all while the
/// reminders are off or paused. The reminder window exists only on screen.
final class BreaksService: ObservableObject {
    static let shared = BreaksService()
    private(set) static var isLoaded = false

    @Published private(set) var minutesLeft = BreaksSupport.defaultInterval
    @Published private(set) var isPaused = false
    @Published private(set) var isRunning = false

    private var timer: Timer?
    private var resumeTimer: Timer?
    private var countdownTimer: Timer?
    private var activeSeconds: TimeInterval = 0
    private var lastLook = Date()
    private var wakeObserver: NSObjectProtocol?
    private var panel: NSPanel?
    private let model = BreakReminderModel()

    private init() {
        Self.isLoaded = true
        model.onStart = { [weak self] in self?.startBreak() }
        model.onSnooze = { [weak self] in self?.snooze() }
        model.onSkip = { [weak self] in self?.skip() }
    }

    static func syncWithPreferences() {
        guard AppFeature.breaks.isAvailable || isLoaded else { return }
        shared.sync()
    }

    private var interval: Int {
        BreaksSupport.sanitizedInterval(UserDefaults.standard.integer(forKey: DefaultsKey.breaksInterval))
    }

    private var length: Int {
        BreaksSupport.sanitizedLength(UserDefaults.standard.integer(forKey: DefaultsKey.breaksLength))
    }

    private var strings: BreaksStrings { BreaksStrings.localized(L10n.shared.language) }

    func sync() {
        let defaults = UserDefaults.standard
        let wanted = AppFeature.breaks.isAvailable && defaults.bool(forKey: DefaultsKey.breaksEnabled)
        let pausedUntil = defaults.object(forKey: DefaultsKey.breaksPausedUntil) as? Date
        let paused = wanted && (pausedUntil.map { $0 > Date() } ?? false)
        if !paused, pausedUntil != nil {
            defaults.removeObject(forKey: DefaultsKey.breaksPausedUntil)
        }
        isPaused = paused
        resumeTimer?.invalidate()
        resumeTimer = nil
        if paused, let pausedUntil {
            let resume = Timer(fire: pausedUntil, interval: 0, repeats: false) { [weak self] _ in
                self?.sync()
            }
            resume.tolerance = 30
            RunLoop.main.add(resume, forMode: .common)
            resumeTimer = resume
        }
        if wanted && !paused {
            startTimer()
        } else {
            stopTimer()
            closeReminder()
        }
        minutesLeft = BreaksSupport.minutesLeft(active: activeSeconds, intervalMinutes: interval)
    }

    // MARK: Counting

    private func startTimer() {
        guard timer == nil else { return }
        isRunning = true
        lastLook = Date()
        let timer = Timer(timeInterval: BreaksSupport.tick, repeats: true) { [weak self] _ in
            self?.look()
        }
        timer.tolerance = 10
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
        wakeObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification, object: nil, queue: .main
        ) { [weak self] _ in
            // A Mac that slept was a break.
            self?.restartCount()
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
        isRunning = false
        if let wakeObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(wakeObserver)
        }
        wakeObserver = nil
    }

    private func look() {
        let now = Date()
        // A look long after the last one means the Mac was asleep or busy;
        // never count more than two ticks at once.
        let elapsed = min(now.timeIntervalSince(lastLook), BreaksSupport.tick * 2)
        lastLook = now
        guard panel == nil else { return }
        activeSeconds = BreaksSupport.advance(active: activeSeconds, elapsed: elapsed,
                                              idle: Self.idleSeconds(), length: length)
        minutesLeft = BreaksSupport.minutesLeft(active: activeSeconds, intervalMinutes: interval)
        if BreaksSupport.isDue(active: activeSeconds, intervalMinutes: interval) {
            showReminder()
        }
    }

    private func restartCount() {
        activeSeconds = 0
        lastLook = Date()
        minutesLeft = BreaksSupport.minutesLeft(active: 0, intervalMinutes: interval)
    }

    private static func idleSeconds() -> TimeInterval {
        let types: [CGEventType] = [.mouseMoved, .keyDown, .leftMouseDown, .scrollWheel]
        return types.map {
            CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: $0)
        }.min() ?? 0
    }

    // MARK: Actions

    func takeBreakNow() {
        guard AppFeature.breaks.isAvailable else { return }
        if panel == nil { showReminder() }
        startBreak()
    }

    func pauseForAnHour() {
        UserDefaults.standard.set(Date().addingTimeInterval(3600), forKey: DefaultsKey.breaksPausedUntil)
        sync()
    }

    func resume() {
        UserDefaults.standard.removeObject(forKey: DefaultsKey.breaksPausedUntil)
        restartCount()
        sync()
    }

    private func snooze() {
        let due = TimeInterval(interval * 60)
        activeSeconds = max(0, due - BreaksSupport.snooze)
        finishReminder()
    }

    private func skip() {
        activeSeconds = 0
        finishReminder()
    }

    private func startBreak() {
        countdownTimer?.invalidate()
        model.phase = .counting(length)
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            self?.countdownTick()
        }
        RunLoop.main.add(timer, forMode: .common)
        countdownTimer = timer
    }

    private func countdownTick() {
        guard case .counting(let left) = model.phase else { return }
        if left > 1 {
            model.phase = .counting(left - 1)
            return
        }
        countdownTimer?.invalidate()
        countdownTimer = nil
        model.phase = .done
        NSSound(named: "Glass")?.play()
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { [weak self] in
            guard let self, self.model.phase == .done else { return }
            self.skip()
        }
    }

    private func finishReminder() {
        lastLook = Date()
        minutesLeft = BreaksSupport.minutesLeft(active: activeSeconds, intervalMinutes: interval)
        closeReminder()
    }

    // MARK: Reminder window

    private func showReminder() {
        guard panel == nil else { return }
        let style = BreaksStyle.sanitized(UserDefaults.standard.string(forKey: DefaultsKey.breaksStyle))
        let mouse = NSEvent.mouseLocation
        guard let screen = NSScreen.screens.first(where: { NSMouseInRect(mouse, $0.frame, false) })
                ?? NSScreen.main else { return }
        model.phase = .asking
        model.fullScreen = style == .fullScreen
        model.strings = strings

        let frame: NSRect
        if style == .fullScreen {
            frame = screen.frame
        } else {
            let size = NSSize(width: 340, height: 168)
            let visible = screen.visibleFrame
            frame = NSRect(x: visible.maxX - size.width - 16, y: visible.minY + 16,
                           width: size.width, height: size.height)
        }
        let panel = BreakPanel(contentRect: frame, styleMask: [.borderless, .nonactivatingPanel],
                               backing: .buffered, defer: false)
        panel.level = style == .fullScreen ? .screenSaver : .floating
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = style == .card
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        let hosting = NSHostingView(rootView: BreakReminderView(model: model))
        hosting.frame = NSRect(origin: .zero, size: frame.size)
        panel.contentView = hosting
        panel.alphaValue = 0
        panel.orderFrontRegardless()
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.25
            panel.animator().alphaValue = 1
        }
        self.panel = panel
        if style == .fullScreen { startBreak() }
    }

    private func closeReminder() {
        countdownTimer?.invalidate()
        countdownTimer = nil
        model.phase = .asking
        guard let panel else { return }
        self.panel = nil
        panel.orderOut(nil)
        panel.contentView = nil
        panel.close()
    }

    // MARK: Menu bar panel

    func showMenu() {
        let strings = self.strings
        let menu = NSMenu()
        var actions: [BreakMenuAction] = []
        func add(_ title: String, _ handler: @escaping () -> Void) {
            let action = BreakMenuAction(handler)
            actions.append(action)
            let item = NSMenuItem(title: title, action: #selector(BreakMenuAction.run), keyEquivalent: "")
            item.target = action
            menu.addItem(item)
        }
        let enabled = UserDefaults.standard.bool(forKey: DefaultsKey.breaksEnabled)
        if !enabled {
            add(strings.enable) {
                UserDefaults.standard.set(true, forKey: DefaultsKey.breaksEnabled)
                BreaksService.shared.resume()
            }
        } else if isPaused {
            add(strings.resume) { [weak self] in self?.resume() }
        } else {
            add(strings.start) { [weak self] in self?.takeBreakNow() }
            add(strings.pauseHour) { [weak self] in self?.pauseForAnHour() }
        }
        menu.popUp(positioning: nil, at: NSEvent.mouseLocation, in: nil)
        withExtendedLifetime(actions) {}
    }
}

private final class BreakMenuAction: NSObject {
    private let handler: () -> Void

    init(_ handler: @escaping () -> Void) {
        self.handler = handler
    }

    @objc func run() {
        handler()
    }
}

private final class BreakPanel: OverlayPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

final class BreakReminderModel: ObservableObject {
    enum Phase: Equatable {
        case asking
        case counting(Int)
        case done
    }

    @Published var phase: Phase = .asking
    var fullScreen = false
    var strings = BreaksStrings.localized(.enUS)
    var onStart: () -> Void = {}
    var onSnooze: () -> Void = {}
    var onSkip: () -> Void = {}
}

private struct BreakReminderView: View {
    @ObservedObject var model: BreakReminderModel

    var body: some View {
        if model.fullScreen {
            fullScreen
        } else {
            card
        }
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "figure.walk")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 30, height: 30)
                    .background(Brand.accent, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                Text(headline)
                    .font(.system(size: 14, weight: .semibold))
                Spacer(minLength: 0)
            }
            Text(detail)
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            HStack(spacing: 8) {
                switch model.phase {
                case .asking:
                    Button(model.strings.start, action: model.onStart)
                        .buttonStyle(.borderedProminent)
                        .tint(Brand.accent)
                    Button(model.strings.snooze, action: model.onSnooze)
                    Spacer(minLength: 0)
                    Button(model.strings.skip, action: model.onSkip)
                        .buttonStyle(.borderless)
                case .counting:
                    Spacer(minLength: 0)
                    Button(model.strings.skip, action: model.onSkip)
                        .buttonStyle(.borderless)
                case .done:
                    EmptyView()
                }
            }
            .controlSize(.regular)
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.10), lineWidth: 1)
        )
    }

    private var fullScreen: some View {
        ZStack {
            Rectangle().fill(.ultraThickMaterial)
            Color.black.opacity(0.35)
            VStack(spacing: 18) {
                Image(systemName: "figure.walk")
                    .font(.system(size: 44, weight: .semibold))
                    .foregroundStyle(Brand.accent)
                Text(headline)
                    .font(.system(size: 30, weight: .bold))
                Text(model.strings.reminderBody)
                    .font(.system(size: 15))
                    .foregroundStyle(.secondary)
                if case .counting(let left) = model.phase {
                    Text(BreaksSupport.countdown(left))
                        .font(.system(size: 64, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                }
                HStack(spacing: 12) {
                    if model.phase != .done {
                        Button(model.strings.snooze, action: model.onSnooze)
                        Button(model.strings.skip, action: model.onSkip)
                    }
                }
                .controlSize(.large)
            }
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
            .padding(40)
        }
        .environment(\.colorScheme, .dark)
    }

    private var headline: String {
        model.phase == .done ? model.strings.done : model.strings.reminderTitle
    }

    private var detail: String {
        if case .counting(let left) = model.phase {
            return BreaksSupport.countdown(left)
        }
        return model.phase == .done ? "" : model.strings.reminderBody
    }
}
