// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import SwiftUI

/// Hide menu bar icons: the switch, how to arrange the divider, and when
/// the icons tuck themselves away again.
struct MenuBarHiderSettings: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var service = MenuBarHiderService.shared
    @AppStorage(DefaultsKey.menuBarHiderEnabled) private var enabled = true
    @AppStorage(DefaultsKey.menuBarHiderAutoHide) private var autoHide = false
    @AppStorage(DefaultsKey.menuBarHiderDelay) private var delay = 10
    @AppStorage(DefaultsKey.menuBarHiderStartHidden) private var startHidden = false

    private var strings: MenuBarHiderStrings { MenuBarHiderStrings.localized(l10n.language) }

    var body: some View {
        SettingsCard(title: strings.title) {
            SettingsRow(symbol: "chevron.compact.left", title: strings.enable, caption: strings.howTo) {
                Toggle(strings.enable, isOn: $enabled)
                    .labelsHidden()
                    .onChange(of: enabled) { _, _ in MenuBarHiderService.syncWithPreferences() }
            }
            if enabled {
                HStack {
                    Spacer()
                    Button(service.isCollapsed ? strings.showNow : strings.hideNow) { service.toggle() }
                }
                if service.dividerMisplaced {
                    Label(strings.wrongOrder, systemImage: "exclamationmark.triangle.fill")
                        .font(.caption)
                        .foregroundStyle(.orange)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Divider()
                SettingsRow(symbol: "timer", title: strings.autoHide) {
                    Toggle(strings.autoHide, isOn: $autoHide).labelsHidden()
                }
                if autoHide {
                    SettingsRow(symbol: nil, title: strings.delay) {
                        Picker(strings.delay, selection: $delay) {
                            ForEach([5, 10, 30, 60], id: \.self) { seconds in
                                Text(String(format: strings.secondsFormat,
                                            locale: Locale(identifier: l10n.language.rawValue), seconds))
                                    .tag(seconds)
                            }
                        }
                        .labelsHidden()
                        .pickerStyle(.menu)
                        .fixedSize()
                    }
                }
                SettingsRow(symbol: "eye.slash", title: strings.startHidden) {
                    Toggle(strings.startHidden, isOn: $startHidden).labelsHidden()
                }
            }
            Text(strings.nativeNote)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .toggleStyle(.switch)
    }
}
