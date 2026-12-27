// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import SwiftUI

/// Free Up RAM in the menu panel: the answer, the heaviest apps and a way to
/// the full page with the transparency test and the guide.
struct PanelMemoryReliefView: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var service = MemoryReliefService.shared

    var onClose: () -> Void

    private var strings: MemoryReliefStrings { MemoryReliefStrings.localized(l10n.language) }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            header
            MemoryReliefStatus(overview: service.overview, showsDetails: false)
                .panelCard()
            if let outcome = service.outcome {
                MemoryReliefOutcomeLabel(outcome: outcome)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .panelCard()
            }
            VStack(alignment: .leading, spacing: 8) {
                ForEach(service.apps.prefix(6)) { app in
                    MemoryReliefAppRow(app: app, compact: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .panelCard()
        }
        .onAppear {
            PanelInteractionState.shared.viewKeepsPopoverOpen = true
            service.refresh()
        }
        .onDisappear { PanelInteractionState.shared.viewKeepsPopoverOpen = false }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var header: some View {
        HStack(spacing: 8) {
            Label(strings.title, systemImage: AppFeature.memoryRelief.symbolName)
                .font(.system(size: 12, weight: .semibold))
            Spacer()
            button("arrow.clockwise", l10n.s.homebrewRefresh) { service.refresh() }
            button("gearshape", l10n.s.menuSettings) {
                SettingsRouter.shared.page = .memoryRelief
                appDelegate()?.openSettingsWindow()
            }
            button("xmark.circle.fill", l10n.s.uninstallerCancel, action: onClose)
        }
    }

    private func button(_ symbol: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .frame(width: 22, height: 22)
        }
        .buttonStyle(.plain)
        .help(label)
        .accessibilityLabel(label)
    }
}
