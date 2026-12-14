// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import SwiftUI

final class BreakReminderModel: ObservableObject {
    enum Phase: Equatable {
        case asking
        case counting(deadline: ContinuousClock.Instant, duration: TimeInterval)
        case done
        case pomodoroRunning(phase: NotchTimerPhase, deadline: ContinuousClock.Instant?, remaining: TimeInterval, duration: TimeInterval)
        case pomodoro(phase: NotchTimerPhase, next: NotchTimerPhase?)
    }

    @Published var phase: Phase = .asking
    var fullScreen = false
    var language: AppLanguage = .enUS
    var breakLength = 60
    var onStart: () -> Void = {}
    var onSnooze: () -> Void = {}
    var onSkip: () -> Void = {}
    var onNext: () -> Void = {}
    var onDismiss: () -> Void = {}
    var onTogglePomodoro: () -> Void = {}
}

struct BreakReminderView: View {
    static let cardWidth: CGFloat = 376
    static let pomodoroWidth: CGFloat = 268

    @ObservedObject var model: BreakReminderModel
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    private var strings: BreaksStrings { BreaksStrings.localized(model.language) }
    private var pomodoro: NotchActivityStrings { FeatureStrings.notchActivities(model.language) }
    private var dismissTitle: String { FeatureStrings.notchNotifications(model.language).dismiss }

    var body: some View {
        if case let .pomodoroRunning(phase, deadline, remaining, duration) = model.phase {
            if let deadline {
                TimelineView(.periodic(from: .now, by: 1)) { _ in
                    let time = ContinuousClock.now.duration(to: deadline).components
                    let left = max(0, Double(time.seconds) + Double(time.attoseconds) / 1e18)
                    pomodoroCard(phase, remaining: left, duration: duration, paused: false)
                }
            } else {
                pomodoroCard(phase, remaining: remaining, duration: duration, paused: true)
            }
        } else if model.fullScreen {
            ZStack {
                Color.black.opacity(reduceTransparency ? 1 : 0.84)
                    .ignoresSafeArea()
                    .accessibilityHidden(true)
                card
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            card
        }
    }

    private var card: some View {
        let shape = RoundedRectangle(cornerRadius: model.fullScreen ? 24 : 17, style: .continuous)
        return VStack(alignment: .leading, spacing: model.fullScreen ? 20 : 14) {
            header
            if case .counting(let deadline, let duration) = model.phase {
                countdown(deadline: deadline, duration: duration)
            }
            controls
        }
        .padding(model.fullScreen ? 28 : 17)
        .frame(width: model.fullScreen ? 456 : Self.cardWidth, alignment: .leading)
        .background(panelColor, in: shape)
        .overlay {
            shape.strokeBorder(.primary.opacity(0.12), lineWidth: 1)
                .allowsHitTesting(false)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .contain)
    }

    private func pomodoroCard(_ phase: NotchTimerPhase, remaining: TimeInterval,
                              duration: TimeInterval, paused: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: 15, style: .continuous)
        let seconds = Int(remaining.rounded(.up))
        return VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 8) {
                Image(systemName: "timer")
                    .foregroundStyle(Brand.accent)
                    .frame(width: 28, height: 28)
                    .background(Brand.accent.opacity(0.13), in: RoundedRectangle(cornerRadius: 8))
                    .accessibilityHidden(true)
                Text(pomodoro.phase(phase))
                    .font(.system(size: 12, weight: .semibold))
                    .lineLimit(2)
                Spacer(minLength: 2)
                Text(BreaksSupport.countdown(seconds))
                    .font(.system(size: 22, weight: .medium, design: .rounded))
                    .monospacedDigit()
                    .fixedSize()
                    .accessibilityLabel(String(format: strings.minutes, seconds / 60) + ", "
                                        + String(format: strings.seconds, seconds % 60))
                control(paused ? "play.fill" : "pause.fill",
                        title: paused ? pomodoro.resume : Strings.localized(model.language).actionPause,
                        action: model.onTogglePomodoro)
                control("xmark", title: dismissTitle, action: model.onDismiss)
            }
            GeometryReader { proxy in
                Capsule().fill(Brand.accent.opacity(0.14))
                Capsule().fill(Brand.accent)
                    .frame(width: proxy.size.width * min(max(0, remaining / max(1, duration)), 1))
            }
            .frame(height: 3)
            .accessibilityHidden(true)
        }
        .padding(12)
        .frame(width: Self.pomodoroWidth)
        .background(panelColor, in: shape)
        .overlay { shape.strokeBorder(.primary.opacity(0.12)).allowsHitTesting(false) }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func control(_ symbol: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(.secondary)
                .frame(width: 22, height: 24)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .help(title)
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: phaseSymbol)
                .font(.system(size: model.fullScreen ? 22 : 18, weight: .semibold))
                .foregroundStyle(Brand.accent)
                .frame(width: model.fullScreen ? 48 : 38, height: model.fullScreen ? 48 : 38)
                .background(Brand.accent.opacity(0.13), in: RoundedRectangle(cornerRadius: 11))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                if case .pomodoro(let phase, let next) = model.phase, next != nil {
                    Text(pomodoro.phase(phase))
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Brand.accent)
                }
                Text(heading)
                    .font(.system(size: model.fullScreen ? 22 : 16, weight: .semibold))
                    .accessibilityAddTraits(.isHeader)
                if case .asking = model.phase {
                    Text(strings.reminderBody)
                        .font(.system(size: model.fullScreen ? 14 : 12))
                        .foregroundStyle(.secondary)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)

            if case .asking = model.phase {
                Text(breakDuration)
                    .font(.system(size: 11, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(Brand.accent)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 4)
                    .background(Brand.accent.opacity(0.10), in: Capsule())
                    .fixedSize()
                    .accessibilityLabel(strings.length + " " + breakDuration)
            }
        }
    }

    private func countdown(deadline: ContinuousClock.Instant, duration: TimeInterval) -> some View {
        TimelineView(.periodic(from: .now, by: 1)) { _ in
            let time = ContinuousClock.now.duration(to: deadline).components
            let remaining = max(0, Double(time.seconds) + Double(time.attoseconds) / 1e18)
            let seconds = Int(remaining.rounded(.up))
            VStack(alignment: .leading, spacing: 10) {
                Text(BreaksSupport.countdown(seconds))
                    .font(.system(size: model.fullScreen ? 55 : 34, weight: .medium, design: .rounded))
                    .monospacedDigit()
                    .accessibilityLabel(String(format: strings.minutes, seconds / 60) + ", "
                                        + String(format: strings.seconds, seconds % 60))
                GeometryReader { proxy in
                    Capsule().fill(Brand.accent.opacity(0.16))
                    Capsule().fill(Brand.accent)
                        .frame(width: proxy.size.width * min(remaining / max(1, duration), 1))
                }
                .frame(height: 4)
                .accessibilityHidden(true)
            }
        }
    }

    @ViewBuilder
    private var controls: some View {
        switch model.phase {
        case .asking:
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) {
                    takeBreak.fixedSize()
                    snooze.fixedSize()
                    Spacer(minLength: 4)
                    skip.fixedSize()
                }
                VStack(alignment: .leading, spacing: 7) {
                    takeBreak
                    snooze
                    skip
                }
            }
        case .counting:
            skip
        case .pomodoroRunning:
            EmptyView()
        case .done, .pomodoro(_, nil):
            dismiss
        case .pomodoro(_, let next?):
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) {
                    start(next).fixedSize()
                    Spacer(minLength: 4)
                    dismiss.fixedSize()
                }
                VStack(alignment: .leading, spacing: 7) {
                    start(next)
                    dismiss
                }
            }
        }
    }

    private var snooze: some View {
        Button(strings.snooze, action: model.onSnooze)
            .buttonStyle(.bordered)
    }

    private var skip: some View {
        quietAction(strings.skip, perform: model.onSkip)
    }

    private var dismiss: some View {
        quietAction(dismissTitle, perform: model.onDismiss)
    }

    private func quietAction(_ title: String, perform: @escaping () -> Void) -> some View {
        Button(action: perform) {
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // Keep white primary labels legible against the same blue in either appearance.
    private static let actionBlue = Color(red: 0.1451, green: 0.3882, blue: 0.9216)

    private var takeBreak: some View {
        Button(strings.start, action: model.onStart)
            .buttonStyle(.borderedProminent)
            .tint(Self.actionBlue)
    }

    private func start(_ phase: NotchTimerPhase) -> some View {
        Button(pomodoro.start + " " + pomodoro.phase(phase), action: model.onNext)
            .buttonStyle(.borderedProminent)
            .tint(Self.actionBlue)
    }

    private var heading: String {
        switch model.phase {
        case .asking: return strings.reminderTitle
        case .counting: return strings.title
        case .done: return strings.done
        case .pomodoro(_, nil): return pomodoro.pomodoroFinished
        case .pomodoro: return pomodoro.finished
        case .pomodoroRunning(let phase, _, _, _): return pomodoro.phase(phase)
        }
    }

    private var phaseSymbol: String {
        switch model.phase {
        case .asking, .counting: return "figure.walk"
        case .done, .pomodoro(_, nil): return "checkmark"
        case .pomodoro, .pomodoroRunning: return "timer"
        }
    }

    private var breakDuration: String {
        if model.breakLength < 60 { return String(format: strings.seconds, model.breakLength) }
        return String(format: strings.minutes, model.breakLength / 60)
    }

    private var panelColor: Color {
        colorScheme == .dark
            ? Color(red: 0.09, green: 0.11, blue: 0.15)
            : Color(red: 0.98, green: 0.99, blue: 1)
    }
}
