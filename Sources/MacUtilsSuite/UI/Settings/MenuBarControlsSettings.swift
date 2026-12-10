// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import SwiftUI

/// Menu bar controls on the General page: a switch per control. A control
/// whose feature is not installed says which one to install.
struct MenuBarControlsSettings: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var features = FeatureRuntime.shared

    private var strings: MenuBarControlsStrings { MenuBarControlsStrings.localized(l10n.language) }

    var body: some View {
        SettingsCard(title: strings.title) {
            Text(strings.intro)
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            ForEach(MenuBarControl.allCases) { control in
                MenuBarControlRow(control: control, strings: strings, revision: features.revision)
            }
            Text(strings.rightClick)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

private struct MenuBarControlRow: View {
    let control: MenuBarControl
    let strings: MenuBarControlsStrings
    let revision: Int
    @ObservedObject private var l10n = L10n.shared
    @AppStorage private var shown: Bool

    init(control: MenuBarControl, strings: MenuBarControlsStrings, revision: Int) {
        self.control = control
        self.strings = strings
        self.revision = revision
        _shown = AppStorage(wrappedValue: false, control.defaultsKey)
    }

    private var caption: String {
        guard control.feature.isAvailable else {
            let name = control.feature.hubTitle(l10n.s, hub: FeatureStrings.hub(l10n.language))
            return String(format: strings.needsFeatureFormat,
                          locale: Locale(identifier: l10n.language.rawValue), name)
        }
        return control.isSwitch ? strings.toggleCaption : strings.popoverCaption
    }

    var body: some View {
        // Drawn here rather than as a SettingsRow: the title comes from a
        // list of controls, and search finds the card by its own keywords.
        HStack(alignment: .center, spacing: 10) {
            Image(systemName: control.symbol(on: false))
                .foregroundStyle(.secondary)
                .frame(width: 20)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(control.title(strings))
                Text(caption).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Toggle(control.title(strings), isOn: $shown)
                .labelsHidden()
                .disabled(!control.feature.isAvailable)
                .onChange(of: shown) { _, _ in MenuBarControlsService.shared.syncWithPreferences() }
        }
    }
}
