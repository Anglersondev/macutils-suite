// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import SwiftUI
import WebKit

struct MiniPlayerView: View {
    @ObservedObject var service: MiniPlayerService
    let webView: WKWebView
    @ObservedObject private var l10n = L10n.shared
    @State private var typed = ""
    @State private var invalid = false
    @FocusState private var editing: Bool
    private var text: NotchMiniPlayerStrings { .localized(l10n.language) }
    private var actions: MouseActionStrings { .localized(l10n.language) }

    var body: some View {
        VStack(spacing: 0) {
            bar
            MiniPlayerPage(webView: webView)
        }
        .ignoresSafeArea()
        .background(.black)
        .onChange(of: service.address) { _, value in if !editing { typed = value } }
        .onAppear { typed = service.address }
    }

    private var bar: some View {
        HStack(spacing: 4) {
            Menu {
                ForEach(MiniPlayerSupport.sites, id: \.bundleID) { site in
                    Button(site.name) { if let url = URL(string: site.bundleID) { service.load(url) } }
                }
            } label: {
                Image(systemName: "square.grid.2x2")
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
            .help(actions.openWebsite).accessibilityLabel(actions.openWebsite)
            button("chevron.left", actions.back, action: service.goBack).disabled(!service.canGoBack)
            TextField(text.addressHint, text: $typed)
                .textFieldStyle(.plain).font(.system(size: 11))
                .foregroundStyle(invalid ? .orange : .primary)
                .focused($editing)
                .onSubmit {
                    invalid = !service.load(typed: typed)
                    if !invalid { editing = false }
                }
                .onChange(of: typed) { _, _ in invalid = false }
                .padding(.horizontal, 8).frame(height: 20)
                .background(.white.opacity(0.1), in: Capsule())
                .help(invalid ? actions.websiteInvalid : text.addressHint)
            button(service.videoOnly ? "doc.richtext" : "play.rectangle", service.videoOnly ? text.wholePage : text.videoOnly,
                   action: service.toggleVideoOnly)
            button(service.isLarge ? "arrow.down.right.and.arrow.up.left" : "arrow.up.left.and.arrow.down.right",
                   service.isLarge ? text.smaller : text.larger, action: service.toggleSize)
            button("safari", FeatureStrings.commandBar(l10n.language).openInBrowser, action: service.openInBrowser)
        }
        // Past the window's close button.
        .padding(.leading, 30).padding(.trailing, 8)
        .frame(height: 30)
    }

    private func button(_ symbol: String, _ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 12, weight: .medium)).frame(width: 24, height: 22)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain).help(title).accessibilityLabel(title)
    }
}

private struct MiniPlayerPage: NSViewRepresentable {
    let webView: WKWebView
    func makeNSView(context: Context) -> WKWebView { webView }
    func updateNSView(_ view: WKWebView, context: Context) {}
}

/// What the island opens with nothing playing, chosen where it is shown.
struct NotchPlayerMenu: View {
    let title: String
    var size: CGFloat = 13
    var maxWidth: CGFloat = 200
    @ObservedObject private var l10n = L10n.shared
    @AppStorage(DefaultsKey.notchPreferredPlayer) private var player = NotchPreferredPlayer.automatic
    @State private var installed: [NotchPreferredPlayer.Choice] = []

    var body: some View {
        let actions = MouseActionStrings.localized(l10n.language)
        let music = FeatureStrings.notchMusicExtras(l10n.language)
        Menu {
            row(NotchPreferredPlayer.automatic, music.automaticSource)
            ForEach(NotchPreferredPlayer.choices(in: installed, including: player), id: \.bundleID) { row($0.bundleID, $0.name) }
            Divider()
            ForEach(NotchPreferredPlayer.sites, id: \.bundleID) { row($0.bundleID, $0.name) }
            Divider()
            Button(actions.openApp) {
                NotchService.shared.perform {
                    MouseButtonAppChooser.choose(prompt: actions.chooseAppPrompt) { path in
                        if let app = NotchPreferredPlayer.appChoice(path: path) { player = app }
                    }
                }
            }
            Button(actions.openWebsite) { NotchService.shared.perform { NotchPlayerSitePrompt.show() } }
            if MiniPlayerSupport.isOn() {
                Divider()
                Button(NotchMiniPlayerStrings.localized(l10n.language).title) {
                    NotchService.shared.perform { MiniPlayerService.shared.show() }
                }
            }
        } label: {
            Text(title).lineLimit(1).truncationMode(.tail)
        }
        .menuStyle(.borderlessButton)
        .frame(maxWidth: maxWidth)
        .fixedSize()
        .font(.system(size: size))
        .foregroundStyle(.secondary)
        .help(music.preferredPlayer)
        .accessibilityLabel(music.preferredPlayer)
        .accessibilityValue(title)
        .task { installed = await NotchPreferredPlayer.loadInstalled() ?? installed }
    }

    private func row(_ id: String, _ name: String) -> some View {
        Button { player = id } label: {
            if player == id { Label(name, systemImage: "checkmark") } else { Text(name) }
        }
    }
}

/// Asks for a site's address from the island, where no page is open to type in.
enum NotchPlayerSitePrompt {
    static func show(typed: String? = nil, invalid: Bool = false) {
        let language = L10n.shared.language
        let actions = MouseActionStrings.localized(language)
        let alert = NSAlert()
        alert.messageText = FeatureStrings.notchMusicExtras(language).preferredPlayer
        alert.informativeText = invalid ? actions.websiteInvalid : actions.websiteLabel
        alert.addButton(withTitle: actions.save)
        alert.addButton(withTitle: actions.cancel)
        let field = NSTextField(frame: CGRect(x: 0, y: 0, width: 300, height: 24))
        field.placeholderString = NotchMiniPlayerStrings.localized(language).addressHint
        field.stringValue = typed ?? NotchPreferredPlayer.site(for: NotchPreferredPlayer.choice())?.absoluteString ?? ""
        alert.accessoryView = field
        alert.window.initialFirstResponder = field
        NonModalAlert.present(alert) { response in
            guard response == .alertFirstButtonReturn else { return }
            guard let site = NotchPreferredPlayer.siteChoice(typed: field.stringValue) else {
                return show(typed: field.stringValue, invalid: true)
            }
            UserDefaults.standard.set(site, forKey: DefaultsKey.notchPreferredPlayer)
        }
    }
}
