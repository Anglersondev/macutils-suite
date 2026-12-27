// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import ServiceManagement
import SwiftUI

/// Free Up RAM as a Settings page: whether the Mac needs memory at all, the
/// apps holding it, the transparency test, and what helps against what does not.
struct MemoryReliefView: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var service = MemoryReliefService.shared
    @Environment(\.controlActiveState) private var controlActiveState
    @State private var refreshTimer: Timer?

    private var strings: MemoryReliefStrings { MemoryReliefStrings.localized(l10n.language) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SettingsLayout.groupSpacing) {
                SettingsCard(title: l10n.s.memorySection) {
                    MemoryReliefStatus(overview: service.overview, showsDetails: true)
                }
                appsCard
                effectsCard
                guideCard
            }
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
            .padding(SettingsLayout.pageInset)
        }
        .onAppear {
            service.refresh()
            updateTimer(for: controlActiveState)
        }
        .onDisappear { stopTimer() }
        .onChange(of: controlActiveState) { _, state in updateTimer(for: state) }
    }

    // MARK: Apps

    private var appsCard: some View {
        SettingsCard(title: strings.appsTitle) {
            Text(strings.appsCaption)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            if let outcome = service.outcome {
                MemoryReliefOutcomeLabel(outcome: outcome)
            }
            if service.apps.isEmpty, service.overview == nil {
                ProgressView().controlSize(.small).frame(maxWidth: .infinity)
            }
            ForEach(service.apps) { app in
                Divider()
                MemoryReliefAppRow(app: app)
            }
        }
    }

    // MARK: Transparency test

    private var effectsCard: some View {
        SettingsCard(title: strings.effectsTitle) {
            Text(strings.effectsCaption)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            if let before = service.before { reading(1, before) }
            if let after = service.after { reading(2, after) }
            if let before = service.before, let after = service.after {
                Text(resultText(MemoryReliefSupport.compare(before: before, after: after)))
                    .font(.system(size: 12, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
            }
            if service.isMeasuringDisplay {
                // A spinner would make the screen draw while it is being measured.
                Text(strings.measuring).font(.caption).foregroundStyle(.secondary)
            } else if service.displayReadingFailed {
                Text(strings.effectsFailed).font(.caption).foregroundStyle(.orange)
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) { effectsButtons }
                VStack(alignment: .leading, spacing: 8) { effectsButtons }
            }
            .controlSize(.small)
        }
    }

    @ViewBuilder
    private var effectsButtons: some View {
        Button(service.before == nil ? strings.measureFirst : strings.measureAgain) { service.measureDisplay() }
            .disabled(service.isMeasuringDisplay)
        Button(l10n.s.permissionOpenSettings) { openAccessibilitySettings() }
        if service.before != nil {
            Button(strings.startOver) { service.resetDisplayTest() }
                .disabled(service.isMeasuringDisplay)
        }
    }

    private func reading(_ number: Int, _ reading: MemoryReliefSupport.DisplayReading) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "\(number).circle.fill").foregroundStyle(Brand.accent)
            Text(verbatim: "\(MetricFormat.bytes(reading.bytes)) RAM · "
                 + String(format: "%.1f%% CPU", locale: MetricFormat.locale, reading.cpuPercent))
                .font(.system(size: 12, weight: .medium))
                .monospacedDigit()
            if reading.reducesTransparency {
                MemoryReliefTag(text: strings.reduceTransparency, color: .secondary)
            }
            Spacer(minLength: 0)
        }
    }

    private func resultText(_ result: MemoryReliefSupport.DisplayResult) -> String {
        switch result {
        case .sameSetting: return strings.effectsSameSetting
        case .better: return strings.effectsBetter
        case .noChange: return strings.effectsNoChange
        case .worse: return strings.effectsWorse
        case .mixed: return strings.effectsMixed
        }
    }

    private func openAccessibilitySettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.Accessibility-Settings.extension")
        else { return }
        NSWorkspace.shared.open(url)
    }

    // MARK: Guide

    private var guideCard: some View {
        SettingsCard(title: strings.guideTitle) {
            SettingsRow(symbol: "xmark.app", title: strings.guideQuit, caption: strings.guideQuitCaption) {
                MemoryReliefTag(text: strings.tagHelps, color: .green)
            }
            Divider()
            SettingsRow(symbol: "person.crop.circle", title: strings.guideLogin, caption: strings.guideLoginCaption) {
                MemoryReliefTag(text: strings.tagHelps, color: .green)
            }
            Button(l10n.s.permissionOpenSettings) { SMAppService.openSystemSettingsLoginItems() }
                .controlSize(.small)
                .padding(.leading, settingsRowTextInset)
            Divider()
            SettingsRow(symbol: "restart", title: strings.guideRestart, caption: strings.guideRestartCaption) {
                MemoryReliefTag(text: strings.tagHelps, color: .green)
            }
            Divider()
            SettingsRow(symbol: "square.on.square", title: strings.guideEffects,
                        caption: strings.guideEffectsCaption) {
                MemoryReliefTag(text: strings.tagDepends, color: .orange)
            }
            Divider()
            SettingsRow(symbol: "sparkles", title: strings.guidePurge, caption: strings.guidePurgeCaption) {
                MemoryReliefTag(text: strings.tagPlacebo, color: .red)
            }
            Divider()
            SettingsRow(symbol: "terminal", title: strings.guideDebloat, caption: strings.guideDebloatCaption) {
                MemoryReliefTag(text: strings.tagAvoid, color: .red)
            }
        }
    }

    // MARK: Refresh

    /// Reads only while this page is open in the active window.
    private func updateTimer(for state: ControlActiveState) {
        guard state != .inactive else {
            stopTimer()
            return
        }
        guard refreshTimer == nil else { return }
        service.refresh()
        let timer = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { _ in
            // The test reads what the screen costs, so the list stands still.
            if !service.isMeasuringDisplay { service.refresh() }
        }
        timer.tolerance = 1
        refreshTimer = timer
    }

    private func stopTimer() {
        refreshTimer?.invalidate()
        refreshTimer = nil
    }
}

/// Pressure, use and a plain answer to "do I need to do anything?".
struct MemoryReliefStatus: View {
    let overview: MemoryReliefService.Overview?
    let showsDetails: Bool
    @ObservedObject private var l10n = L10n.shared

    private var strings: MemoryReliefStrings { MemoryReliefStrings.localized(l10n.language) }

    var body: some View {
        if let overview {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Text(l10n.s.memoryPressure).font(.system(size: 11)).foregroundStyle(.secondary)
                    PressureIndicator(pressure: MemoryPressure(kernelLevel: overview.pressureLevel))
                    Spacer(minLength: 4)
                    Text(verbatim: "\(MetricFormat.bytes(overview.used)) / \(MetricFormat.bytes(overview.total))")
                        .font(.system(size: 11, weight: .medium))
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
                if let verdict {
                    Text(verdict)
                        .font(.system(size: showsDetails ? 13 : 11, weight: .medium))
                        .fixedSize(horizontal: false, vertical: true)
                }
                if showsDetails {
                    detail(l10n.s.memorySwapUsed, overview.swapUsed)
                    detail(l10n.s.memoryCompressed, overview.compressed)
                    detail(l10n.s.memoryCachedFiles, overview.cached)
                }
            }
        } else {
            ProgressView().controlSize(.small).frame(maxWidth: .infinity)
        }
    }

    private var verdict: String? {
        guard let overview else { return nil }
        switch MemoryReliefSupport.need(kernelPressureLevel: overview.pressureLevel) {
        case .enough?: return strings.enough
        case .tight?: return strings.tight
        case .critical?: return strings.critical
        case nil: return nil
        }
    }

    @ViewBuilder
    private func detail(_ label: String, _ bytes: UInt64?) -> some View {
        if let bytes {
            HStack {
                Text(label)
                Spacer(minLength: 8)
                Text(MetricFormat.bytes(bytes)).monospacedDigit()
            }
            .font(.system(size: 11))
            .foregroundStyle(.secondary)
        }
    }
}

struct MemoryReliefAppRow: View {
    let app: MemoryReliefApp
    var compact = false
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var service = MemoryReliefService.shared

    private var strings: MemoryReliefStrings { MemoryReliefStrings.localized(l10n.language) }

    var body: some View {
        HStack(spacing: 8) {
            Image(nsImage: ResponsibleProcess.icon(for: app.pid))
                .resizable()
                .frame(width: compact ? 18 : 22, height: compact ? 18 : 22)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text(app.name)
                    .font(.system(size: compact ? 11 : 12.5))
                    .lineLimit(1)
                    .truncationMode(.middle)
                if let note {
                    Text(note)
                        .font(.system(size: compact ? 9.5 : 10.5))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 4)
            Text(MetricFormat.bytes(app.bytes))
                .font(.system(size: compact ? 10.5 : 12, weight: .medium))
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .fixedSize()
            if service.busy.contains(app.pid) {
                ProgressView().controlSize(.small)
            } else if app.canQuit {
                Button(strings.quit) { service.quit(app) }
                    .fixedSize()
                Button { service.restart(app) } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .help(strings.restart)
                .accessibilityLabel(strings.restart)
            }
        }
        .buttonStyle(.bordered)
        .controlSize(compact ? .mini : .small)
    }

    private var note: String? {
        var parts: [String] = []
        if app.isBackground { parts.append(strings.background) }
        if let lastUsed = app.lastUsed {
            let formatter = RelativeDateTimeFormatter()
            formatter.locale = Locale(identifier: l10n.language.rawValue)
            // "now" instead of the literal "in 0 seconds".
            formatter.dateTimeStyle = .named
            parts.append(String(format: strings.lastUsedFormat,
                                formatter.localizedString(for: min(lastUsed, Date()), relativeTo: Date())))
        }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }
}

struct MemoryReliefOutcomeLabel: View {
    let outcome: MemoryReliefService.Outcome
    @ObservedObject private var l10n = L10n.shared

    var body: some View {
        let strings = MemoryReliefStrings.localized(l10n.language)
        Group {
            switch outcome {
            case let .freed(name, bytes):
                Label(String(format: strings.freedFormat, name, MetricFormat.bytes(bytes)),
                      systemImage: "checkmark.circle.fill")
            case let .restarted(name, before, after):
                Label(String(format: strings.restartedFormat, name, MetricFormat.bytes(before),
                             MetricFormat.bytes(after)),
                      systemImage: "arrow.clockwise.circle.fill")
            case let .stillOpen(name):
                Label(String(format: strings.stillOpenFormat, name), systemImage: "exclamationmark.triangle.fill")
            }
        }
        .font(.system(size: 11, weight: .medium))
        .foregroundStyle(Brand.accent)
        .fixedSize(horizontal: false, vertical: true)
    }
}

struct MemoryReliefTag: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.system(size: 10, weight: .semibold))
            .foregroundStyle(color == .secondary ? Color.secondary : Color.primary)
            .padding(.horizontal, 7)
            .padding(.vertical, 2)
            .background(Capsule().fill(color.opacity(0.2)))
            .fixedSize()
    }
}
