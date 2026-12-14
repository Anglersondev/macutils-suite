// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import SwiftUI
import UniformTypeIdentifiers

extension MouseActionStrings {
    func title(for action: MouseSystemAction) -> String {
        switch action {
        case .missionControl: return missionControl
        case .appWindows: return appWindows
        case .showDesktop: return showDesktop
        case .launchpad: return launchpad
        case .spaceLeft: return spaceLeft
        case .spaceRight: return spaceRight
        case .back: return back
        case .forward: return forward
        case .middleClick: return middleClick
        case .newTab: return newTab
        case .closeTab: return closeTab
        case .reopenTab: return reopenTab
        case .zoomIn: return zoomIn
        case .zoomOut: return zoomOut
        case .playPause: return playPause
        case .nextTrack: return nextTrack
        case .previousTrack: return previousTrack
        case .volumeUp: return volumeUp
        case .volumeDown: return volumeDown
        case .mute: return mute
        case .screenshotArea: return screenshotArea
        case .screenshotFull: return screenshotFull
        case .screenshotOptions: return screenshotOptions
        case .lockScreen: return lockScreen
        case .lookUp: return lookUp
        case .spotlight: return spotlight
        case .doNothing: return doNothing
        }
    }

    func title(for group: MouseSystemAction.Group) -> String {
        switch group {
        case .desktops: return groupDesktops
        case .navigation: return groupNavigation
        case .media: return groupMedia
        case .system: return groupSystem
        }
    }
}

extension MouseButtonAction {
    /// The name a row shows for this action, in the person's language.
    func title(_ strings: MouseActionStrings, language: AppLanguage) -> String {
        switch self {
        case .shortcut(let shortcut):
            return shortcut.displayString
        case .system(let action):
            return strings.title(for: action)
        case .windowLayout(let action):
            return action.title(FeatureStrings.windowLayout(language))
        case .tool(let tool):
            return tool.feature.hubTitle(Strings.localized(language), hub: FeatureStrings.hub(language),
                                         language: language)
        case .quickToggle(let toggle):
            return toggle.radialTitle
        case .openApp(let path):
            let name = (FileManager.default.displayName(atPath: path) as NSString).deletingPathExtension
            return String(format: strings.openFormat, name)
        case .openURL(let address):
            return String(format: strings.openFormat, URL(string: address)?.host ?? address)
        }
    }

    var symbolName: String {
        switch self {
        case .shortcut: return "keyboard"
        case .system(let action): return action.symbolName
        case .windowLayout(let action): return action.symbolName
        case .tool(let tool): return tool.symbolName
        case .quickToggle(let toggle): return toggle.symbolName
        case .openApp: return "app"
        case .openURL: return "globe"
        }
    }

    /// False when the action belongs to a feature that is switched off in
    /// Features, so the button would do nothing until it comes back.
    var isReady: Bool {
        switch self {
        case .windowLayout: return AppFeature.windowLayout.isAvailable
        case .tool(let tool): return tool.isRunnable()
        case .quickToggle(let toggle): return toggle.feature.isAvailable
        case .shortcut, .system, .openApp, .openURL: return true
        }
    }
}

/// The list a mouse button or keyboard key picks its job from: ready-made Mac actions in
/// groups, the app's own tools and toggles, and three ways to make one up.
/// Built only while the popover is open, and the list itself is lazy.
struct MouseButtonActionPicker: View {
    let inputName: String
    let current: MouseButtonAction?
    let recordTitle: String
    var requiresShortcutModifier = true
    let choose: (MouseButtonAction) -> Void
    /// Opening the app chooser closes the popover first, so the parent runs it.
    let chooseApp: () -> Void

    @ObservedObject private var l10n = L10n.shared
    @State private var query = ""
    @State private var mode = Mode.list
    @State private var website = ""
    @State private var websiteInvalid = false
    @State private var recordError: String?

    private enum Mode { case list, record, website }

    private enum Pick {
        case record, app, website
        case action(MouseButtonAction)
    }

    private struct Entry: Identifiable {
        let action: MouseButtonAction
        let title: String
        var id: String { action.storageValue }
    }

    private struct ActionGroup: Identifiable {
        let id: String
        let title: String
        let entries: [Entry]
    }

    private var strings: MouseActionStrings { .localized(l10n.language) }

    private var groups: [ActionGroup] {
        let strings = strings
        let language = l10n.language
        func entries(_ actions: [MouseButtonAction]) -> [Entry] {
            actions.map { Entry(action: $0, title: $0.title(strings, language: language)) }
        }
        var all = MouseSystemAction.Group.allCases.map { group in
            ActionGroup(id: "system-\(group)", title: strings.title(for: group),
                  entries: entries(MouseSystemAction.allCases.filter { $0.group == group }.map { .system($0) }))
        }
        all.append(ActionGroup(id: "layout", title: strings.groupWindowLayout,
                         entries: entries(WindowLayoutAction.shortcutActions.map { .windowLayout($0) })))
        all.append(ActionGroup(id: "tools", title: strings.groupTools,
                         entries: entries(RadialMenuTool.allCases.map { .tool($0) })))
        all.append(ActionGroup(id: "toggles", title: strings.groupToggles,
                         entries: entries(RadialMenuQuickToggle.allCases.map { .quickToggle($0) })))
        let text = query.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return all }
        return all.compactMap { group in
            if group.title.localizedStandardContains(text) { return group }
            let found = group.entries.filter { $0.title.localizedStandardContains(text) }
            return found.isEmpty ? nil : ActionGroup(id: group.id, title: group.title, entries: found)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(String(format: strings.pickerTitleFormat, inputName))
                .font(.headline)
                .lineLimit(2)
            switch mode {
            case .list: list
            case .record: recorder
            case .website: websiteForm
            }
        }
        .padding(14)
        .frame(width: 340)
        .frame(height: mode == .list ? 470 : nil)
    }

    private var list: some View {
        let groups = groups
        return VStack(alignment: .leading, spacing: 8) {
            TextField(strings.searchPlaceholder, text: $query)
                .textFieldStyle(.roundedBorder)
            if groups.isEmpty {
                Text(strings.noResults)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        if query.isEmpty {
                            groupHeader(strings.groupCustom)
                            actionRow(strings.recordShortcut, symbol: "keyboard", pick: .record)
                            actionRow(strings.openApp, symbol: "app", pick: .app)
                            actionRow(strings.openWebsite, symbol: "globe", pick: .website)
                        }
                        ForEach(groups) { group in
                            groupHeader(group.title)
                            ForEach(group.entries) { entry in
                                actionRow(entry.title, symbol: entry.action.symbolName,
                                          pick: .action(entry.action), isCurrent: entry.action == current)
                            }
                        }
                    }
                    .padding(.horizontal, 4)
                }
            }
        }
    }

    private func groupHeader(_ title: String) -> some View {
        Text(title)
            .font(.caption.weight(.semibold))
            .foregroundStyle(.secondary)
            .padding(.top, 10)
            .padding(.bottom, 4)
            .padding(.horizontal, 8)
            .accessibilityAddTraits(.isHeader)
    }

    private func actionRow(_ title: String, symbol: String, pick: Pick,
                           isCurrent: Bool = false) -> some View {
        Button {
            handle(pick)
        } label: {
            HStack(spacing: 6) {
                Label(title, systemImage: symbol)
                Spacer(minLength: 4)
                if isCurrent {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.tint)
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, 8)
            .frame(minHeight: 26)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isCurrent ? .isSelected : [])
        .overlay(alignment: .bottom) { Divider().padding(.horizontal, 8) }
    }

    private var recorder: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(strings.recordPrompt)
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            ShortcutRecorderButton(shortcut: currentShortcut ?? GlobalShortcut.keepAwakeDefault,
                                   isEnabled: true,
                                   waitingTitle: l10n.s.shortcutPressKeys,
                                   requiresModifier: requiresShortcutModifier,
                                   emptyTitle: currentShortcut == nil ? recordTitle : nil,
                                   notCapturedAction: { recordError = l10n.s.shortcutNotCaptured },
                                   recordingChanged: { if $0 { recordError = nil } },
                                   invalidAction: { recordError = l10n.s.shortcutInvalid },
                                   captureAction: { choose(.shortcut($0)) })
                .frame(width: 160)
            if let recordError {
                Text(recordError)
                    .font(.caption)
                    .foregroundStyle(.orange)
            }
            HStack {
                Spacer()
                Button(strings.cancel) { mode = .list }
            }
        }
    }

    private var websiteForm: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField(strings.websiteLabel, text: $website)
                .textFieldStyle(.roundedBorder)
                .onSubmit(saveWebsite)
                .onChange(of: website) { _, _ in websiteInvalid = false }
            if websiteInvalid {
                Text(strings.websiteInvalid)
                    .font(.caption)
                    .foregroundStyle(.orange)
            }
            HStack {
                Button(strings.cancel) { mode = .list }
                Spacer()
                Button(strings.save, action: saveWebsite)
                    .keyboardShortcut(.defaultAction)
            }
        }
    }

    private var currentShortcut: GlobalShortcut? {
        if case .shortcut(let shortcut)? = current { return shortcut }
        return nil
    }

    private func handle(_ pick: Pick) {
        switch pick {
        case .record:
            recordError = nil
            mode = .record
        case .app:
            chooseApp()
        case .website:
            if case .openURL(let address)? = current { website = address }
            websiteInvalid = false
            mode = .website
        case .action(let action):
            choose(action)
        }
    }

    private func saveWebsite() {
        guard let address = MouseButtonAction.webAddress(website) else {
            websiteInvalid = true
            return
        }
        choose(.openURL(address))
    }
}

enum MouseButtonAppChooser {
    /// Asks for an application without blocking the settings window. Only a
    /// real application bundle comes back.
    static func choose(prompt: String, completion: @escaping (String) -> Void) {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.application]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.prompt = prompt
        panel.directoryURL = URL(fileURLWithPath: "/Applications", isDirectory: true)
        panel.begin { response in
            guard response == .OK, let url = panel.url,
                  MouseButtonAction.isApplicationPath(url.path) else { return }
            completion(url.path)
        }
    }
}
