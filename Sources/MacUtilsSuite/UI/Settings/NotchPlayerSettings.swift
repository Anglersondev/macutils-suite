// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint
// Modifications Copyright (C) 2026 Anglerson

import SwiftUI

/// What the island opens when nothing is playing: a music app on this Mac, a
/// listed music site, or any other app or site the person adds.
struct NotchPlayerSettings: View {
    private static let pickApp = "pick-app", typeSite = "type-site"

    @ObservedObject private var l10n = L10n.shared
    @AppStorage(DefaultsKey.notchPreferredPlayer) private var player = NotchPreferredPlayer.automatic
    @State private var installed: [NotchPreferredPlayer.Choice]?
    @State private var isTypingSite = false
    @State private var address = ""
    @State private var addressIsInvalid = false

    private var music: NotchMusicExtrasStrings { FeatureStrings.notchMusicExtras(l10n.language) }
    private var actions: MouseActionStrings { .localized(l10n.language) }

    var body: some View {
        SettingsRow(symbol: "arrow.up.forward.app", title: music.preferredPlayer, caption: music.preferredPlayerHint) {
            Picker(music.preferredPlayer, selection: selection) {
                Text(music.automaticSource).tag(NotchPreferredPlayer.automatic)
                ForEach(NotchPreferredPlayer.choices(in: installed ?? [], including: player), id: \.bundleID) { app in
                    Text(app.name).tag(app.bundleID)
                }
                Divider()
                ForEach(NotchPreferredPlayer.sites, id: \.bundleID) { site in
                    Text(site.name).tag(site.bundleID)
                }
                Divider()
                Text(actions.openApp).tag(Self.pickApp)
                Text(actions.openWebsite).tag(Self.typeSite)
            }
            .labelsHidden()
        }
        .task {
            guard let choices = await NotchPreferredPlayer.loadInstalled(), !Task.isCancelled else { return }
            installed = choices
        }
        if isTypingSite {
            siteForm.padding(.leading, settingsRowTextInset)
        }
    }

    /// The last two rows ask for an app or an address instead of being saved.
    private var selection: Binding<String> {
        Binding(get: { player }, set: { choice in
            isTypingSite = choice == Self.typeSite
            switch choice {
            case Self.pickApp:
                MouseButtonAppChooser.choose(prompt: actions.chooseAppPrompt) { path in
                    if let app = NotchPreferredPlayer.appChoice(path: path) { player = app }
                }
            case Self.typeSite:
                address = NotchPreferredPlayer.site(for: player)?.absoluteString ?? ""
                addressIsInvalid = false
            default:
                player = choice
            }
        })
    }

    private var siteForm: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                TextField(actions.websiteLabel, text: $address)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit(saveSite)
                    .onChange(of: address) { _, _ in addressIsInvalid = false }
                Button(actions.cancel) { isTypingSite = false }
                Button(actions.save, action: saveSite)
            }
            if addressIsInvalid {
                Text(actions.websiteInvalid).font(.caption).foregroundStyle(.orange)
            }
        }
    }

    private func saveSite() {
        guard let site = NotchPreferredPlayer.siteChoice(typed: address) else {
            addressIsInvalid = true
            return
        }
        player = site
        isTypingSite = false
    }
}
