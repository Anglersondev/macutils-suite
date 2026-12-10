// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import SwiftUI

/// Night Shift on the Energy page. Its own view, so CoreBrightness loads
/// only once the feature is installed and the page is open.
struct NightShiftSettingsCard: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var service = NightShiftService.shared

    private var strings: NightShiftStrings { NightShiftStrings.localized(l10n.language) }

    var body: some View {
        SettingsCard {
            if service.isSupported {
                SettingsRow(symbol: "moon.stars", title: strings.toggle, caption: strings.toggleCaption) {
                    Toggle(strings.toggle, isOn: Binding(get: { service.isOn },
                                                         set: { service.setOn($0) }))
                        .labelsHidden()
                }
                SettingsRow(symbol: "thermometer.sun", title: strings.strength) {
                    NightShiftStrengthSlider(strings: strings, width: 220)
                }
                HStack {
                    Spacer()
                    Button(strings.schedule) { NightShiftService.openScheduleSettings() }
                }
            } else {
                SettingsRow(symbol: "moon.stars", title: strings.title, caption: strings.unsupported) {
                    EmptyView()
                }
            }
        }
        .onAppear { service.refresh() }
    }
}

/// The warmth slider; it previews while dragging and commits on release.
struct NightShiftStrengthSlider: View {
    @ObservedObject private var service = NightShiftService.shared
    let strings: NightShiftStrings
    var width: CGFloat = 160
    @State private var draft: Double?

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "sun.min")
                .foregroundStyle(.secondary)
                .help(strings.lessWarm)
                .accessibilityHidden(true)
            Slider(value: Binding(get: { draft ?? service.strength },
                                  set: { value in
                                      draft = value
                                      service.setStrength(value, commit: false)
                                  }),
                   in: 0...1,
                   onEditingChanged: { editing in
                       guard !editing, let value = draft else { return }
                       service.setStrength(value, commit: true)
                       draft = nil
                   })
            .frame(width: width)
            .accessibilityLabel(strings.strength)
            Image(systemName: "sun.max.fill")
                .foregroundStyle(.orange)
                .help(strings.moreWarm)
                .accessibilityHidden(true)
        }
    }
}

/// Night Shift inside the panel's brightness section: a switch and the
/// warmth, in the section's compact style.
struct NightShiftPanelRow: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var service = NightShiftService.shared

    private var strings: NightShiftStrings { NightShiftStrings.localized(l10n.language) }

    var body: some View {
        if service.isSupported {
            VStack(alignment: .leading, spacing: 6) {
                Toggle(isOn: Binding(get: { service.isOn }, set: { service.setOn($0) })) {
                    Label(strings.title, systemImage: "moon.stars")
                        .font(.system(size: 10.5, weight: .medium))
                }
                .toggleStyle(.switch)
                .controlSize(.mini)
                if service.isOn {
                    NightShiftStrengthSlider(strings: strings, width: 150)
                        .controlSize(.small)
                }
            }
            .onAppear { service.refresh() }
        }
    }
}
