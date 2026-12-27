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
    @Published private(set) var pomodoro = NotchTimerSession()
    @Published private(set) var isPomodoroCountdownVisible = false

    private var timer: Timer?
    private var resumeTimer: Timer?
    private let origin = ContinuousClock.now
    private var reminderTask: Task<Void, Never>?
    private var pomodoroTask: Task<Void, Never>?
    private var hideCountdownForPhase = false
    private var previewing = false
    private var activeSeconds: TimeInterval = 0
    private var lastLook = Date()
    private var wakeObserver: NSObjectProtocol?
    private var panel: NSPanel?
    private var model: BreakReminderModel?

    private init() { Self.isLoaded = true }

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
        guard AppFeature.breaks.isAvailable else {
            resumeTimer?.invalidate()
            resumeTimer = nil
            isPaused = false
            stopTimer()
            stopPomodoro()
            closeReminder()
            return
        }
        let wanted = defaults.bool(forKey: DefaultsKey.breaksEnabled)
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
        updateTracking()
        minutesLeft = BreaksSupport.minutesLeft(active: activeSeconds, intervalMinutes: interval)
    }

    // MARK: Counting

    private func updateTracking() {
        let track = AppFeature.breaks.isAvailable && BreaksSupport.shouldTrackUse(
            remindersEnabled: UserDefaults.standard.bool(forKey: DefaultsKey.breaksEnabled),
            remindersPaused: isPaused, pomodoroInProgress: pomodoro.hasSession && !pomodoro.cycleFinished,
            noticeVisible: panel != nil)
        if track { startTimer() } else { stopTimer() }
    }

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
        guard timer != nil else { return }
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
        let left = BreaksSupport.minutesLeft(active: activeSeconds, intervalMinutes: interval)
        if minutesLeft != left { minutesLeft = left }
        if BreaksSupport.isDue(active: activeSeconds, intervalMinutes: interval), !Self.isPresenting {
            showRegularReminder(start: reminderStyle == .fullScreen)
        }
    }

    /// A reminder would land on the screen being shown to others. It waits,
    /// still due, and comes at the first look after the presentation.
    private static var isPresenting: Bool {
        PresentationModeService.isLoaded && PresentationModeService.shared.isActive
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
        guard AppFeature.breaks.isAvailable, !pomodoro.hasSession else { return }
        if model == nil { showRegularReminder(start: true) }
        else { startBreak() }
    }

    func previewReminder() {
        guard AppFeature.breaks.isAvailable, !pomodoro.hasSession else { return }
        closeReminder()
        previewing = true
        showRegularReminder(start: false)
    }

    func pauseForAnHour() {
        UserDefaults.standard.set(Date().addingTimeInterval(3600), forKey: DefaultsKey.breaksPausedUntil)
        if !pomodoro.hasSession { closeReminder() }
        sync()
    }

    func resume() {
        UserDefaults.standard.removeObject(forKey: DefaultsKey.breaksPausedUntil)
        restartCount()
        sync()
    }

    private func snooze() {
        if !previewing { activeSeconds = max(0, TimeInterval(interval * 60) - BreaksSupport.snooze) }
        finishReminder()
    }

    private func skip() {
        if !previewing { activeSeconds = 0 }
        finishReminder()
    }

    private func startBreak() {
        guard let model, model.phase == .asking else { return }
        let deadline = ContinuousClock.now.advanced(by: .seconds(length))
        setPhase(.counting(deadline: deadline, duration: TimeInterval(length)))
        reminderTask?.cancel()
        reminderTask = Task { @MainActor [weak self] in
            do { try await ContinuousClock().sleep(until: deadline, tolerance: .milliseconds(100)) }
            catch { return }
            guard let self, !Task.isCancelled else { return }
            self.setPhase(.done)
            self.playChime()
            do { try await Task.sleep(for: .seconds(3)) } catch { return }
            guard !Task.isCancelled, self.model?.phase == .done else { return }
            self.skip()
        }
    }

    private func finishReminder() {
        lastLook = Date()
        minutesLeft = BreaksSupport.minutesLeft(active: activeSeconds, intervalMinutes: interval)
        closeReminder()
        updateTracking()
    }

    // MARK: Pomodoro

    private var now: TimeInterval {
        let elapsed = origin.duration(to: .now).components
        return Double(elapsed.seconds) + Double(elapsed.attoseconds) / 1e18
    }

    var pomodoroRemaining: TimeInterval { pomodoro.reading(at: now) }

    func startPomodoro() {
        guard AppFeature.breaks.isAvailable, !pomodoro.hasSession else { return }
        closeReminder()
        let configuration = NotchPomodoroConfiguration.load()
        pomodoro.start(mode: .pomodoro, minutes: configuration.focusMinutes, now: now,
                       configuration: configuration)
        hideCountdownForPhase = false
        updateTracking()
        schedulePomodoro()
        syncFloatingPomodoro()
    }

    func pauseOrResumePomodoro() {
        if finishPomodoroIfDue() { return }
        if pomodoro.isRunning { pomodoro.pause(at: now) }
        else if pomodoro.isPaused { pomodoro.resume(at: now) }
        schedulePomodoro()
        syncFloatingPomodoro()
    }

    func advancePomodoro() {
        guard pomodoro.canStartNext else { return }
        closeReminder()
        pomodoro.startNext(at: now)
        hideCountdownForPhase = false
        schedulePomodoro()
        syncFloatingPomodoro()
    }

    func stopPomodoro() {
        pomodoroTask?.cancel()
        pomodoroTask = nil
        guard pomodoro.hasSession else { return }
        pomodoro.cancel()
        closeReminder()
        restartCount()
        updateTracking()
    }

    func showPomodoroCountdown() {
        hideCountdownForPhase = false
        if pomodoro.completed, pomodoro.canStartNext {
            showPomodoroNotice()
        } else {
            syncFloatingPomodoro()
        }
    }

    func syncFloatingPomodoro() {
        guard pomodoro.isRunning || pomodoro.isPaused else { return }
        if !UserDefaults.standard.bool(forKey: DefaultsKey.breaksFloatingPomodoro) || hideCountdownForPhase {
            if isPomodoroCountdownVisible { closeReminder() }
            return
        }
        let deadline = pomodoro.deadline.map { origin.advanced(by: .seconds($0)) }
        let phase = BreakReminderModel.Phase.pomodoroRunning(
            phase: pomodoro.phase, deadline: deadline, remaining: pomodoroRemaining, duration: pomodoro.duration)
        if isPomodoroCountdownVisible { setPhase(phase) }
        else { showReminder(phase, style: .card, width: BreakReminderView.pomodoroWidth) }
    }

    private func schedulePomodoro() {
        pomodoroTask?.cancel()
        pomodoroTask = nil
        guard let deadline = pomodoro.deadline else { return }
        let end = origin.advanced(by: .seconds(deadline))
        pomodoroTask = Task { @MainActor [weak self] in
            do { try await ContinuousClock().sleep(until: end, tolerance: .milliseconds(150)) }
            catch { return }
            guard let self, !Task.isCancelled else { return }
            self.pomodoroTask = nil
            if !self.finishPomodoroIfDue() { self.schedulePomodoro() }
        }
    }

    @discardableResult
    private func finishPomodoroIfDue() -> Bool {
        guard pomodoro.finishIfDue(at: now) else { return false }
        pomodoroTask?.cancel()
        pomodoroTask = nil
        showPomodoroNotice()
        playChime()
        updateTracking()
        return true
    }

    private func showPomodoroNotice() {
        closeReminder()
        showReminder(.pomodoro(phase: pomodoro.phase, next: pomodoro.canStartNext ? pomodoro.nextPhase : nil),
                     style: .card)
    }

    private func dismissReminder() {
        if isPomodoroCountdownVisible {
            hideCountdownForPhase = true
            closeReminder()
        } else if pomodoro.cycleFinished {
            stopPomodoro()
        } else if pomodoro.completed {
            closeReminder()
        } else {
            skip()
        }
    }

    private func playChime() {
        if NotchTimerSupport.isSoundEnabled() { NSSound(named: "Glass")?.play() }
    }

    // MARK: Reminder window

    private var reminderStyle: BreaksStyle {
        BreaksStyle.sanitized(UserDefaults.standard.string(forKey: DefaultsKey.breaksStyle))
    }

    private func showRegularReminder(start: Bool) {
        showReminder(.asking, style: reminderStyle)
        if start { startBreak() }
    }

    private func showReminder(_ phase: BreakReminderModel.Phase, style: BreaksStyle,
                              width: CGFloat = BreakReminderView.cardWidth) {
        guard panel == nil else { return }
        let mouse = NSEvent.mouseLocation
        guard let screen = NSScreen.screens.first(where: { $0.frame.contains(mouse) }) ?? NSScreen.main else {
            previewing = false
            return
        }
        let model = BreakReminderModel()
        model.language = L10n.shared.language
        model.fullScreen = style == .fullScreen
        model.breakLength = length
        model.phase = phase
        model.onStart = { [weak self] in self?.startBreak() }
        model.onSnooze = { [weak self] in self?.snooze() }
        model.onSkip = { [weak self] in self?.skip() }
        model.onNext = { [weak self] in self?.advancePomodoro() }
        model.onDismiss = { [weak self] in self?.dismissReminder() }
        model.onTogglePomodoro = { [weak self] in self?.pauseOrResumePomodoro() }
        let hosting = NSHostingView(rootView: BreakReminderView(model: model))
        let visible = screen.visibleFrame
        let frame = style == .fullScreen
            ? screen.frame
            : NSRect(x: visible.maxX - width - 16, y: visible.minY + 16,
                     width: width, height: ceil(hosting.fittingSize.height))
        let panel = BreakPanel(contentRect: frame, styleMask: [.borderless, .nonactivatingPanel],
                               backing: .buffered, defer: false)
        panel.level = style == .fullScreen ? .screenSaver : .floating
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = style == .card
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        hosting.frame = NSRect(origin: .zero, size: frame.size)
        panel.contentView = hosting
        self.panel = panel
        self.model = model
        if case .pomodoroRunning = phase { isPomodoroCountdownVisible = true }
        panel.orderFrontRegardless()
        updateTracking()
    }

    private func setPhase(_ phase: BreakReminderModel.Phase) {
        guard let model, let panel else { return }
        model.phase = phase
        guard !model.fullScreen else { return }
        let hosting = NSHostingView(rootView: BreakReminderView(model: model))
        var frame = panel.frame
        frame.size.height = ceil(hosting.fittingSize.height)
        hosting.frame = NSRect(origin: .zero, size: frame.size)
        panel.setFrame(frame, display: false)
        panel.contentView = hosting
        panel.invalidateShadow()
    }

    private func closeReminder() {
        reminderTask?.cancel()
        reminderTask = nil
        model = nil
        previewing = false
        if isPomodoroCountdownVisible { isPomodoroCountdownVisible = false }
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
        let timerText = FeatureStrings.notchActivities(L10n.shared.language)
        if pomodoro.canStartNext {
            add(timerText.start + " · " + timerText.phase(pomodoro.nextPhase)) { [weak self] in self?.advancePomodoro() }
        } else if pomodoro.cycleFinished {
            add(timerText.pomodoroFinished) { [weak self] in self?.stopPomodoro() }
        } else if pomodoro.hasSession {
            let label = timerText.phase(pomodoro.phase) + " · "
                + BreaksSupport.countdown(Int(pomodoroRemaining.rounded(.up)))
            if UserDefaults.standard.bool(forKey: DefaultsKey.breaksFloatingPomodoro) {
                add(label) { [weak self] in self?.showPomodoroCountdown() }
            } else {
                menu.addItem(NSMenuItem(title: label, action: nil, keyEquivalent: ""))
            }
            let toggle = pomodoro.isPaused ? timerText.resume : L10n.shared.s.actionPause
            add(toggle) { [weak self] in self?.pauseOrResumePomodoro() }
            add(L10n.shared.s.mediaCancel) { [weak self] in self?.stopPomodoro() }
        } else {
            add(timerText.pomodoro) { [weak self] in self?.startPomodoro() }
        }
        menu.addItem(.separator())
        let enabled = UserDefaults.standard.bool(forKey: DefaultsKey.breaksEnabled)
        if !enabled {
            add(strings.enable) {
                UserDefaults.standard.set(true, forKey: DefaultsKey.breaksEnabled)
                BreaksService.shared.resume()
            }
        } else if isPaused {
            add(strings.resume) { [weak self] in self?.resume() }
        } else {
            if !pomodoro.hasSession { add(strings.start) { [weak self] in self?.takeBreakNow() } }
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
