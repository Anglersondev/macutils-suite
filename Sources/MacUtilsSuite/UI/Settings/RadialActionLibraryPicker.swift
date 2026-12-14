// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import SwiftUI

enum RadialActionLibrary {
    struct Choice: Identifiable {
        let id: String
        let title: String
        let subtitle: String
        let symbol: String
        let keywords: String

        func matches(_ query: String) -> Bool {
            query.isEmpty || [title, subtitle, keywords].contains { $0.localizedStandardContains(query) }
        }
    }

    static func choices() -> [Choice] {
        let language = L10n.shared.language
        let strings = MouseActionStrings.localized(language)
        let captures: Set<MouseSystemAction> = [.screenshotArea, .screenshotFull, .screenshotOptions]
        let system = MouseSystemAction.allCases.filter { $0 != .doNothing }.map {
            return Choice(id: MouseButtonAction.system($0).storageValue, title: strings.title(for: $0),
                          subtitle: strings.title(for: $0.group), symbol: $0.symbolName,
                          keywords: captures.contains($0) ? "screenshot capture print macOS" : "")
        }
        let tools = CommandBarCatalog.radialEntries().map { entry in
            let symbol: String
            if case .symbol(let icon) = entry.icon { symbol = icon } else { symbol = "bolt.circle" }
            return Choice(id: "command:" + entry.id, title: entry.title,
                          subtitle: entry.subtitle, symbol: symbol, keywords: entry.keywords)
        }
        let bar = FeatureStrings.commandBar(language)
        let settings = CommandBarSystemSettings.panes(language: language).map { pane in
            Choice(id: "command:macsettings." + pane.bundleID, title: pane.name,
                   subtitle: bar.sourceMacSettings, symbol: "gearshape.2", keywords: pane.keywords)
        }
        return system + tools + settings
    }

    static func run(_ id: String) {
        if case .system(let action)? = MouseButtonAction(storageValue: id) {
            MouseButtonActionRunner.perform(.system(action)) {
                MouseButtonActionRunner.post($0, userData: OwnKeyEvent.actionShortcutMarker)
            }
            return
        }
        let settingsPrefix = "command:macsettings."
        if id.hasPrefix(settingsPrefix) {
            let pane = String(id.dropFirst(settingsPrefix.count))
            guard !pane.isEmpty,
                  pane.range(of: #"^[A-Za-z0-9.-]+$"#, options: .regularExpression) != nil,
                  let url = CommandBarSystemSettings.url(for: pane) else { return }
            NSWorkspace.shared.open(url)
            return
        }
        guard id.hasPrefix("command:"),
              let entry = CommandBarCatalog.radialEntries().first(where: { $0.id == id.dropFirst(8) })
        else {
            NSSound.beep()
            return
        }
        if case .needsSetup(_, let page) = entry.trouble {
            SettingsRouter.shared.page = page
            (NSApp.delegate as? AppDelegate)?.openSettingsWindow()
        } else {
            entry.run(nil)
        }
    }
}

struct RadialActionLibraryPicker: View {
    let choose: (RadialActionLibrary.Choice) -> Void
    @State private var choices: [RadialActionLibrary.Choice] = []
    @State private var query = ""
    @FocusState private var searchFocused: Bool

    var body: some View {
        let strings = MouseActionStrings.localized(L10n.shared.language)
        let visible = choices.filter { $0.matches(query.trimmingCharacters(in: .whitespacesAndNewlines)) }
        VStack(alignment: .leading, spacing: 10) {
            Text(strings.chooseAction).font(.headline)
            TextField(strings.searchPlaceholder, text: $query)
                .textFieldStyle(.roundedBorder)
                .focused($searchFocused)
            if visible.isEmpty {
                Text(strings.noResults)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 2) {
                        ForEach(visible) { action in
                            Button { choose(action) } label: {
                                HStack(spacing: 9) {
                                    Image(systemName: action.symbol)
                                        .foregroundStyle(Brand.accent)
                                        .frame(width: 22)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(action.title)
                                        Text(action.subtitle).font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                }
                                .padding(.vertical, 4)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            Divider()
                        }
                    }
                }
            }
        }
        .padding(14)
        .frame(width: 390, height: 460)
        .onAppear {
            choices = RadialActionLibrary.choices()
            searchFocused = true
        }
    }
}
