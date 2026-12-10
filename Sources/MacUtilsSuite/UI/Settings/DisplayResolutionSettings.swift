// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import SwiftUI

/// Screen resolution on the Energy page: one row per display with every
/// mode it offers. A new mode is a trial that goes back on its own unless
/// kept. Displays are read when the card appears and when they change, never
/// in the background.
struct DisplayResolutionSettingsCard: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var service = DisplayResolutionService.shared
    @AppStorage(DefaultsKey.displayResolutionShowAll) private var showAll = false

    private var strings: DisplayResolutionStrings { DisplayResolutionStrings.localized(l10n.language) }

    var body: some View {
        SettingsCard {
            if let trial = service.trial {
                trialBanner(deadline: trial.deadline)
            }
            ForEach(service.displays) { display in
                // A display's own name is not a setting to search for, so
                // this row is drawn here rather than as a SettingsRow.
                HStack(alignment: .center, spacing: 10) {
                    Image(systemName: "display")
                        .foregroundStyle(.secondary)
                        .frame(width: 20)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(display.name)
                        if display.options.count < 2 {
                            Text(strings.noModes).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    Spacer()
                    Picker(display.name, selection: selection(for: display)) {
                        ForEach(display.options) { option in
                            Text(label(for: option, on: display)).tag(option.id)
                        }
                    }
                    .labelsHidden()
                    .pickerStyle(.menu)
                    .fixedSize()
                    .disabled(service.trial != nil || display.options.count < 2)
                }
            }
            SettingsRow(symbol: "rectangle.stack", title: strings.showAll, caption: strings.showAllCaption) {
                Toggle(strings.showAll, isOn: $showAll).labelsHidden()
            }
        }
        .onAppear { service.refresh(showAll: showAll) }
        .onChange(of: showAll) { _, value in service.refresh(showAll: value) }
        .onReceive(NotificationCenter.default.publisher(
            for: NSApplication.didChangeScreenParametersNotification)) { _ in
            service.refresh(showAll: showAll)
        }
    }

    private func selection(for display: DisplayResolutionEntry) -> Binding<String> {
        Binding(get: { display.currentID ?? "" },
                set: { id in
                    guard let option = display.options.first(where: { $0.id == id }) else { return }
                    service.tryOption(option, on: display.id, showAll: showAll)
                })
    }

    private func label(for option: DisplayModeOption, on display: DisplayResolutionEntry) -> String {
        var parts = ["\(option.width) × \(option.height)"]
        if showAll, option.isHiDPI { parts.append(strings.hidpi) }
        if display.supportsHiDPI, !option.isHiDPI { parts.append(strings.lowResolution) }
        if showAll, option.refreshRate > 0 { parts.append("\(option.refreshRate) Hz") }
        if option.id == display.currentID { parts.append(strings.current) }
        return parts.joined(separator: " · ")
    }

    private func trialBanner(deadline: Date) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "clock.arrow.circlepath")
                .font(.title3)
                .foregroundStyle(.orange)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(strings.keepTitle).font(.callout.weight(.semibold))
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    let seconds = max(0, Int(deadline.timeIntervalSince(context.date).rounded(.up)))
                    Text(String(format: strings.keepFormat,
                                locale: Locale(identifier: l10n.language.rawValue), seconds))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
            }
            Spacer()
            Button(strings.revert) { service.revert(showAll: showAll) }
            Button(strings.keep) { service.keep(showAll: showAll) }
                .keyboardShortcut(.defaultAction)
        }
        .padding(10)
        .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
    }
}
