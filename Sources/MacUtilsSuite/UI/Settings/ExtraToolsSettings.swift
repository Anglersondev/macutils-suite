// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import SwiftUI
import UniformTypeIdentifiers

/// The Quick Tools sections of the optional tools: modes, presentation mode,
/// translate from screen, floating window, shortcut cheat sheet, screen ruler
/// and breaks. Each section is its own view, so a tool's service is only
/// built when its section is on screen, which is only when it is installed.
struct ExtraToolsSections: View {
    @ObservedObject private var features = FeatureRuntime.shared

    var body: some View {
        if AppFeature.focusModes.isAvailable { FocusModesSettingsSection() }
        if AppFeature.presentationMode.isAvailable { PresentationModeSettingsSection() }
        if AppFeature.screenTranslate.isAvailable { ScreenTranslateSettingsSection() }
        if AppFeature.floatingWindow.isAvailable { FloatingWindowSettingsSection() }
        if AppFeature.shortcutCheatsheet.isAvailable { ShortcutCheatsheetSettingsSection() }
        if AppFeature.screenRuler.isAvailable { ScreenRulerSettingsSection() }
        if AppFeature.breaks.isAvailable { BreaksSettingsSection() }
    }
}

/// The toggle, recorder and failure note every tool with a global shortcut
/// shows, in the order the rest of Quick Tools uses.
private struct ToolShortcutRows: View {
    @ObservedObject private var l10n = L10n.shared
    let role: GlobalShortcutRole
    @Binding var isEnabled: Bool
    let registrationFailed: Bool
    let sync: () -> Void

    var body: some View {
        Toggle(l10n.s.quickToolShortcutToggle, isOn: $isEnabled)
            .onChange(of: isEnabled) { _, _ in sync() }
        ShortcutPreferenceRow(role: role, isEnabled: isEnabled) { sync() }
        if isEnabled, registrationFailed {
            Text(l10n.s.shortcutUnavailable)
                .font(.caption)
                .foregroundStyle(.orange)
        }
    }
}

private struct SettingsCaption: View {
    let text: String
    var style: HierarchicalShapeStyle = .secondary

    var body: some View {
        Text(text)
            .font(.caption)
            .foregroundStyle(style)
            .fixedSize(horizontal: false, vertical: true)
    }
}

private struct PermissionNote: View {
    @ObservedObject private var l10n = L10n.shared
    let text: String
    let action: () -> Void

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(text)
                .font(.caption)
                .foregroundStyle(.orange)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            Button(l10n.s.permissionRequest, action: action)
                .controlSize(.small)
        }
    }
}

// MARK: - Window grid (Window Layout page)

struct WindowOverviewSettingsSection: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var permissions = Permissions.shared
    @ObservedObject private var service = WindowOverviewService.shared
    @AppStorage(DefaultsKey.windowOverviewShortcutEnabled) private var shortcutEnabled = true
    @AppStorage(DefaultsKey.windowOverviewGroupByApp) private var groupByApp = true
    @AppStorage(DefaultsKey.windowOverviewAllDisplays) private var allDisplays = true

    var body: some View {
        let strings = WindowOverviewStrings.localized(l10n.language)
        Section {
            Button {
                WindowOverviewService.shared.show()
            } label: {
                Label(strings.open, systemImage: "square.grid.3x3")
            }
            SettingsCaption(text: strings.caption)
            if !permissions.accessibility {
                PermissionNote(text: strings.needsAccessibility) {
                    Permissions.shared.requestAccessibility()
                    Permissions.shared.openAccessibilitySettings()
                }
            } else if !permissions.screenRecording {
                PermissionNote(text: "\(l10n.s.permissionRequired): \(l10n.s.permissionScreenRecording)") {
                    Permissions.shared.requestScreenRecording()
                }
            }
            Toggle(strings.groupByApp, isOn: $groupByApp)
            Toggle(strings.allDisplays, isOn: $allDisplays)
            SettingsCaption(text: strings.hint, style: .tertiary)
            ToolShortcutRows(role: .windowOverview, isEnabled: $shortcutEnabled,
                             registrationFailed: service.shortcutRegistrationFailed) {
                WindowOverviewService.syncWithPreferences()
            }
        } header: {
            Text(strings.title)
        }
        .settingsFormSectionAnchor(.windowOverview)
    }
}

// MARK: - Modes

private struct FocusModesSettingsSection: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var service = FocusModesService.shared
    @State private var editing: FocusModeProfile?

    var body: some View {
        let strings = FocusModesStrings.localized(l10n.language)
        Section {
            SettingsCaption(text: strings.caption)
            if service.profiles.isEmpty {
                SettingsCaption(text: strings.empty, style: .tertiary)
            }
            ForEach(service.profiles) { profile in
                FocusModeRow(profile: profile,
                             isActive: service.activeID == profile.id,
                             strings: strings,
                             toggle: { FocusModesService.shared.toggle(profile) },
                             edit: { editing = profile })
            }
            if service.profiles.count < FocusModesStore.maximumCount {
                Button {
                    editing = FocusModeProfile(name: "", symbol: FocusModesStore.symbols[0])
                } label: {
                    Label(strings.add, systemImage: "plus")
                }
            }
        } header: {
            Text(strings.title)
        }
        .settingsFormSectionAnchor(.focusModes)
        .sheet(item: $editing) { profile in
            FocusModeEditor(profile: profile,
                            isNew: !service.profiles.contains { $0.id == profile.id },
                            strings: strings) { result in
                switch result {
                case .save(let saved): FocusModesService.shared.save(saved)
                case .delete(let id): FocusModesService.shared.delete(id)
                case .cancel: break
                }
                editing = nil
            }
        }
    }
}

private struct FocusModeRow: View {
    let profile: FocusModeProfile
    let isActive: Bool
    let strings: FocusModesStrings
    let toggle: () -> Void
    let edit: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: profile.symbol)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(isActive ? Color.white : Brand.accent)
                .frame(width: 26, height: 26)
                .background(isActive ? Brand.accent : Brand.accent.opacity(0.14),
                            in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            VStack(alignment: .leading, spacing: 1) {
                Text(profile.name.isEmpty ? "—" : profile.name)
                if isActive {
                    Text(String(format: strings.activeFormat, profile.name))
                        .font(.caption)
                        .foregroundStyle(Brand.accent)
                }
            }
            Spacer(minLength: 8)
            Button(strings.edit, action: edit)
                .controlSize(.small)
            Toggle("", isOn: Binding(get: { isActive }, set: { _ in toggle() }))
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
        }
    }
}

private enum FocusModeEditorResult {
    case save(FocusModeProfile)
    case delete(UUID)
    case cancel
}

private struct FocusModeEditor: View {
    @State var profile: FocusModeProfile
    let isNew: Bool
    let strings: FocusModesStrings
    let finish: (FocusModeEditorResult) -> Void
    @ObservedObject private var l10n = L10n.shared
    @State private var layouts: [SavedWindowLayout] = []

    var body: some View {
        VStack(spacing: 0) {
            Form {
                Section {
                    TextField(strings.name, text: $profile.name)
                    LabeledContent(strings.icon) {
                        HStack(spacing: 6) {
                            ForEach(FocusModesStore.symbols, id: \.self) { symbol in
                                Button {
                                    profile.symbol = symbol
                                } label: {
                                    Image(systemName: symbol)
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(profile.symbol == symbol ? Color.white : Color.primary)
                                        .frame(width: 24, height: 24)
                                        .background(profile.symbol == symbol ? Brand.accent : Color.primary.opacity(0.07),
                                                    in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                Section(strings.openApps) {
                    AppListEditor(bundleIDs: $profile.openApps, addTitle: strings.addApp)
                }
                Section(strings.quitApps) {
                    AppListEditor(bundleIDs: $profile.quitApps, addTitle: strings.addApp)
                }
                Section {
                    Toggle(strings.hideOthers, isOn: $profile.hideOthers)
                    if AppFeature.windowLayout.isAvailable, !layouts.isEmpty {
                        Picker(strings.layout, selection: $profile.layoutID) {
                            Text(strings.layoutNone).tag(UUID?.none)
                            ForEach(layouts) { layout in
                                Text(layout.name).tag(UUID?.some(layout.id))
                            }
                        }
                    }
                }
                Section {
                    TextField(strings.startShortcut, text: $profile.startShortcut,
                              prompt: Text(PresentationModeStrings.localized(l10n.language).shortcutPlaceholder))
                    TextField(strings.endShortcut, text: $profile.endShortcut,
                              prompt: Text(PresentationModeStrings.localized(l10n.language).shortcutPlaceholder))
                    SettingsCaption(text: strings.shortcutCaption)
                }
            }
            .formStyle(.grouped)
            Divider()
            HStack {
                if !isNew {
                    Button(strings.delete, role: .destructive) { finish(.delete(profile.id)) }
                }
                Spacer()
                Button(l10n.s.mediaCancel) { finish(.cancel) }
                    .keyboardShortcut(.cancelAction)
                Button(strings.done) { finish(.save(profile)) }
                    .keyboardShortcut(.defaultAction)
                    .disabled(profile.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(14)
        }
        .frame(width: 460, height: 560)
        .onAppear { layouts = WindowOrganizerLayouts.load() }
    }
}

/// A list of apps by bundle identifier, shown with their icon and name,
/// with an app picker to add more.
private struct AppListEditor: View {
    @Binding var bundleIDs: [String]
    let addTitle: String

    var body: some View {
        ForEach(bundleIDs, id: \.self) { id in
            HStack(spacing: 8) {
                Image(nsImage: Self.icon(for: id))
                    .resizable()
                    .frame(width: 18, height: 18)
                Text(Self.name(for: id))
                    .lineLimit(1)
                Spacer()
                Button {
                    bundleIDs.removeAll { $0 == id }
                } label: {
                    Image(systemName: "minus.circle")
                }
                .buttonStyle(.borderless)
            }
        }
        Button {
            pickApps()
        } label: {
            Label(addTitle, systemImage: "plus")
        }
    }

    private func pickApps() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.application]
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false
        panel.directoryURL = URL(fileURLWithPath: "/Applications", isDirectory: true)
        guard panel.runModal() == .OK else { return }
        let picked = panel.urls.compactMap { Bundle(url: $0)?.bundleIdentifier }
        bundleIDs = FocusModesStore.cleanedApps(bundleIDs + picked)
    }

    private static func appURL(for id: String) -> URL? {
        NSWorkspace.shared.urlForApplication(withBundleIdentifier: id)
    }

    private static func icon(for id: String) -> NSImage {
        guard let url = appURL(for: id) else {
            return NSImage(systemSymbolName: "app.dashed", accessibilityDescription: nil) ?? NSImage()
        }
        return NSWorkspace.shared.icon(forFile: url.path)
    }

    private static func name(for id: String) -> String {
        guard let url = appURL(for: id) else { return id }
        return FileManager.default.displayName(atPath: url.path)
            .replacingOccurrences(of: ".app", with: "")
    }
}

// MARK: - Presentation mode

private struct PresentationModeSettingsSection: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var service = PresentationModeService.shared
    @AppStorage(DefaultsKey.presentationModeShortcutEnabled) private var shortcutEnabled = true
    @AppStorage(DefaultsKey.presentationHideDesktopIcons) private var hideDesktopIcons = true
    @AppStorage(DefaultsKey.presentationHideDock) private var hideDock = true
    @AppStorage(DefaultsKey.presentationHideOtherApps) private var hideOtherApps = false
    @AppStorage(DefaultsKey.presentationKeepDisplayAwake) private var keepDisplayAwake = true
    @AppStorage(DefaultsKey.presentationFocusShortcutStart) private var focusStart = ""
    @AppStorage(DefaultsKey.presentationFocusShortcutEnd) private var focusEnd = ""

    var body: some View {
        let strings = PresentationModeStrings.localized(l10n.language)
        Section {
            Button {
                PresentationModeService.shared.toggle()
            } label: {
                Label(service.isActive ? strings.stop : strings.start,
                      systemImage: service.isActive ? "stop.circle" : "play.rectangle")
            }
            SettingsCaption(text: strings.hubDescription)
            Toggle(strings.hideDesktopIcons, isOn: $hideDesktopIcons)
            Toggle(strings.hideDock, isOn: $hideDock)
            Toggle(strings.hideOtherApps, isOn: $hideOtherApps)
            Toggle(strings.keepDisplayAwake, isOn: $keepDisplayAwake)
            TextField(strings.focusShortcutStart, text: $focusStart, prompt: Text(strings.shortcutPlaceholder))
            TextField(strings.focusShortcutEnd, text: $focusEnd, prompt: Text(strings.shortcutPlaceholder))
            SettingsCaption(text: strings.focusShortcutCaption)
            ToolShortcutRows(role: .presentationMode, isEnabled: $shortcutEnabled,
                             registrationFailed: service.shortcutRegistrationFailed) {
                PresentationModeService.syncWithPreferences()
            }
        } header: {
            Text(strings.title)
        }
        .settingsFormSectionAnchor(.presentationMode)
    }
}

// MARK: - Translate from screen

private struct ScreenTranslateSettingsSection: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var permissions = Permissions.shared
    @ObservedObject private var service = ScreenTranslateService.shared
    @AppStorage(DefaultsKey.screenTranslateShortcutEnabled) private var shortcutEnabled = true
    @AppStorage(DefaultsKey.screenTranslateTarget) private var target = ""

    var body: some View {
        let strings = ScreenTranslateStrings.localized(l10n.language)
        Section {
            Button {
                ScreenTranslateService.shared.start()
            } label: {
                Label(strings.title, systemImage: "character.bubble")
            }
            SettingsCaption(text: strings.selectHint)
            if needsNewerMacOS {
                SettingsCaption(text: strings.needsNewerMacOS)
            }
            if !permissions.screenRecording {
                PermissionNote(text: "\(l10n.s.permissionRequired): \(l10n.s.permissionScreenRecording)") {
                    Permissions.shared.requestScreenRecording()
                }
            }
            Picker(strings.targetLanguage, selection: $target) {
                Text(strings.sameAsApp).tag("")
                ForEach(ScreenTranslateSupport.targetIdentifiers, id: \.self) { identifier in
                    Text(languageName(identifier)).tag(identifier)
                }
            }
            ToolShortcutRows(role: .screenTranslate, isEnabled: $shortcutEnabled,
                             registrationFailed: service.shortcutRegistrationFailed) {
                ScreenTranslateService.syncWithPreferences()
            }
        } header: {
            Text(strings.title)
        }
        .settingsFormSectionAnchor(.screenTranslate)
    }

    /// Translation on the device arrived with macOS 15; before it, the card
    /// shows the recognized text to copy.
    private var needsNewerMacOS: Bool {
        if #available(macOS 15.0, *) { return false }
        return true
    }

    private func languageName(_ identifier: String) -> String {
        let locale = Locale(identifier: l10n.language.rawValue)
        return locale.localizedString(forIdentifier: identifier)?.localizedCapitalized ?? identifier
    }
}

// MARK: - Floating window

private struct FloatingWindowSettingsSection: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var permissions = Permissions.shared
    @ObservedObject private var service = FloatingWindowService.shared
    @AppStorage(DefaultsKey.floatingWindowShortcutEnabled) private var shortcutEnabled = true
    @AppStorage(DefaultsKey.floatingWindowFrameRate) private var frameRate = FloatingWindowSupport.defaultFrameRate

    var body: some View {
        let strings = FloatingWindowStrings.localized(l10n.language)
        Section {
            HStack {
                Button {
                    FloatingWindowService.shared.start()
                } label: {
                    Label(strings.start, systemImage: "pip")
                }
                if service.openCount > 0 {
                    Spacer()
                    Button(strings.closeAll) { FloatingWindowService.shared.closeAll() }
                }
            }
            SettingsCaption(text: strings.selectHint)
            if !permissions.screenRecording {
                PermissionNote(text: "\(l10n.s.permissionRequired): \(l10n.s.permissionScreenRecording)") {
                    Permissions.shared.requestScreenRecording()
                }
            }
            Picker(strings.frameRate, selection: $frameRate) {
                Text(strings.frameRateLow).tag(10)
                Text(strings.frameRateMedium).tag(20)
                Text(strings.frameRateHigh).tag(30)
            }
            SettingsCaption(text: strings.frameRateCaption)
            ToolShortcutRows(role: .floatingWindow, isEnabled: $shortcutEnabled,
                             registrationFailed: service.shortcutRegistrationFailed) {
                FloatingWindowService.syncWithPreferences()
            }
        } header: {
            Text(strings.title)
        }
        .settingsFormSectionAnchor(.floatingWindow)
    }
}

// MARK: - Shortcut cheat sheet

private struct ShortcutCheatsheetSettingsSection: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var permissions = Permissions.shared
    @ObservedObject private var service = ShortcutCheatsheetService.shared
    @AppStorage(DefaultsKey.shortcutCheatsheetShortcutEnabled) private var shortcutEnabled = true
    @AppStorage(DefaultsKey.shortcutCheatsheetHoldEnabled) private var holdEnabled = true
    @AppStorage(DefaultsKey.shortcutCheatsheetHoldDelay) private var holdDelay = ShortcutCheatsheetSupport.defaultDelay

    var body: some View {
        let strings = ShortcutCheatsheetStrings.localized(l10n.language)
        Section {
            Button {
                ShortcutCheatsheetService.shared.show()
            } label: {
                Label(strings.open, systemImage: "command.square")
            }
            if !permissions.accessibility {
                PermissionNote(text: strings.needsAccessibility) {
                    Permissions.shared.requestAccessibility()
                    Permissions.shared.openAccessibilitySettings()
                }
            }
            Toggle(strings.holdCommand, isOn: $holdEnabled)
                .onChange(of: holdEnabled) { _, _ in ShortcutCheatsheetService.syncWithPreferences() }
            Picker(strings.holdDelay, selection: $holdDelay) {
                Text(strings.delayShort).tag(0.6)
                Text(strings.delayMedium).tag(1.0)
                Text(strings.delayLong).tag(1.6)
            }
            .disabled(!holdEnabled)
            SettingsCaption(text: strings.holdCaption)
            ToolShortcutRows(role: .shortcutCheatsheet, isEnabled: $shortcutEnabled,
                             registrationFailed: service.shortcutRegistrationFailed) {
                ShortcutCheatsheetService.syncWithPreferences()
            }
        } header: {
            Text(strings.title)
        }
        .settingsFormSectionAnchor(.shortcutCheatsheet)
    }
}

// MARK: - Screen ruler

private struct ScreenRulerSettingsSection: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var service = ScreenRulerService.shared
    @AppStorage(DefaultsKey.screenRulerShortcutEnabled) private var shortcutEnabled = true
    @AppStorage(DefaultsKey.screenRulerUnit) private var unit = ScreenRulerUnit.points.rawValue

    var body: some View {
        let strings = ScreenRulerStrings.localized(l10n.language)
        Section {
            Button {
                ScreenRulerService.shared.show()
            } label: {
                Label(strings.open, systemImage: "ruler")
            }
            SettingsCaption(text: strings.hint)
            Picker(strings.units, selection: $unit) {
                Text(strings.points).tag(ScreenRulerUnit.points.rawValue)
                Text(strings.pixels).tag(ScreenRulerUnit.pixels.rawValue)
            }
            SettingsCaption(text: strings.unitsCaption)
            ToolShortcutRows(role: .screenRuler, isEnabled: $shortcutEnabled,
                             registrationFailed: service.shortcutRegistrationFailed) {
                ScreenRulerService.syncWithPreferences()
            }
        } header: {
            Text(strings.title)
        }
        .settingsFormSectionAnchor(.screenRuler)
    }
}

// MARK: - Breaks

private struct BreaksSettingsSection: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var service = BreaksService.shared
    @AppStorage(DefaultsKey.breaksEnabled) private var enabled = false
    @AppStorage(DefaultsKey.breaksInterval) private var interval = BreaksSupport.defaultInterval
    @AppStorage(DefaultsKey.breaksLength) private var length = BreaksSupport.defaultLength
    @AppStorage(DefaultsKey.breaksStyle) private var style = BreaksStyle.card.rawValue

    var body: some View {
        let strings = BreaksStrings.localized(l10n.language)
        Section {
            BreakPomodoroSettings(service: service, session: service.pomodoro)
            Toggle(strings.enable, isOn: $enabled)
                .onChange(of: enabled) { _, _ in BreaksService.shared.sync() }
            SettingsCaption(text: strings.hubDescription)
            Picker(strings.every, selection: $interval) {
                ForEach(BreaksSupport.intervals, id: \.self) { minutes in
                    Text(String(format: strings.minutes, minutes)).tag(minutes)
                }
            }
            .onChange(of: interval) { _, _ in BreaksService.shared.sync() }
            .disabled(!enabled)
            Picker(strings.length, selection: $length) {
                ForEach(BreaksSupport.lengths, id: \.self) { seconds in
                    Text(seconds < 60
                         ? String(format: strings.seconds, seconds)
                         : String(format: strings.minutes, seconds / 60)).tag(seconds)
                }
            }
            Picker(strings.style, selection: $style) {
                Text(strings.styleCard).tag(BreaksStyle.card.rawValue)
                Text(strings.styleFullScreen).tag(BreaksStyle.fullScreen.rawValue)
            }
            ViewThatFits(in: .horizontal) {
                HStack {
                    reminderActions(strings)
                }
                .fixedSize(horizontal: true, vertical: false)
                VStack(alignment: .leading, spacing: 8) {
                    reminderActions(strings)
                }
            }
            .buttonStyle(.bordered)
        } header: {
            Text(strings.title)
        }
        .settingsFormSectionAnchor(.breaks)
    }

    @ViewBuilder
    private func reminderActions(_ strings: BreaksStrings) -> some View {
        Button(strings.start, action: service.takeBreakNow)
            .disabled(service.pomodoro.hasSession)
        Button(FeatureStrings.notchEditor(l10n.language).preview, action: service.previewReminder)
            .disabled(service.pomodoro.hasSession)
        if enabled {
            if service.isPaused {
                Button(strings.resume, action: service.resume)
            } else {
                Button(strings.pauseHour, action: service.pauseForAnHour)
            }
        }
    }
}

private struct BreakPomodoroSettings: View {
    let service: BreaksService
    let session: NotchTimerSession
    @ObservedObject private var l10n = L10n.shared
    @AppStorage(DefaultsKey.notchPomodoroFocusMinutes) private var focusMinutes = 25
    @AppStorage(DefaultsKey.notchPomodoroShortBreakMinutes) private var shortBreakMinutes = 5
    @AppStorage(DefaultsKey.notchPomodoroLongBreakMinutes) private var longBreakMinutes = 15
    @AppStorage(DefaultsKey.notchPomodoroLongBreakInterval) private var longBreakInterval = 4
    @AppStorage(DefaultsKey.notchPomodoroTotalSessions) private var totalSessions = 4
    @AppStorage(DefaultsKey.breaksFloatingPomodoro) private var floatingCountdown = true
    @State private var optionsExpanded = false

    private var text: NotchActivityStrings { FeatureStrings.notchActivities(l10n.language) }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: "timer")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Brand.accent)
                    .frame(width: 36, height: 36)
                    .background(Brand.accent.opacity(0.13), in: RoundedRectangle(cornerRadius: 10))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 3) {
                    Text(text.pomodoro)
                        .font(.headline)
                        .accessibilityAddTraits(.isHeader)
                    Text(status)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                if !session.completed {
                    BreakPomodoroClock(service: service, session: session,
                                       initialMinutes: binding(.focus).wrappedValue)
                }
            }
            HStack(spacing: 8) {
                mainAction
                if session.hasSession && !session.cycleFinished {
                    Button(l10n.s.mediaCancel, action: service.stopPomodoro)
                }
            }
            .controlSize(.regular)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Brand.accent.opacity(0.07), in: RoundedRectangle(cornerRadius: 10))

        Toggle(BreaksStrings.floatingCountdown(l10n.language), isOn: $floatingCountdown)
            .onChange(of: floatingCountdown) { _, _ in
                if floatingCountdown { service.showPomodoroCountdown() }
                else { service.syncFloatingPomodoro() }
            }
        if floatingCountdown, (session.isRunning || session.isPaused), !service.isPomodoroCountdownVisible {
            Button(FeatureStrings.notchEditor(l10n.language).preview, action: service.showPomodoroCountdown)
        }

        DisclosureGroup(FeatureStrings.mouseClickDebounce(l10n.language).moreOptions, isExpanded: $optionsExpanded) {
            ForEach(NotchPomodoroOption.allCases) { option in
                let value = binding(option)
                Stepper(value: value, in: option.range) {
                    LabeledContent(title(for: option)) {
                        Text(option.isDuration
                             ? String(format: BreaksStrings.localized(l10n.language).minutes, value.wrappedValue)
                             : String(value.wrappedValue))
                            .monospacedDigit()
                    }
                }
            }
            SettingsCaption(text: text.pomodoroHint)
        }
    }

    private var status: String {
        if session.cycleFinished { return text.pomodoroFinished }
        guard session.hasSession else { return text.focus }
        let progress = String(format: text.sessionProgress, session.sessionNumber, session.configuration.totalSessions)
        let phase = session.completed ? text.finished : text.phase(session.phase)
        return "\(phase) · \(progress)"
    }

    private var mainAction: some View {
        let title: String
        let symbol: String
        let action: () -> Void
        if session.cycleFinished {
            title = l10n.s.supportIntroDoneButton
            symbol = "checkmark"
            action = service.stopPomodoro
        } else if session.canStartNext {
            title = "\(text.start) \(text.phase(session.nextPhase))"
            symbol = "play.fill"
            action = service.advancePomodoro
        } else if session.hasSession {
            title = session.isPaused ? text.resume : l10n.s.actionPause
            symbol = session.isPaused ? "play.fill" : "pause.fill"
            action = service.pauseOrResumePomodoro
        } else {
            title = text.start
            symbol = "play.fill"
            action = service.startPomodoro
        }
        return Button(action: action) {
            Label(title, systemImage: symbol)
        }
        .buttonStyle(.borderedProminent)
        .tint(Brand.accent)
    }

    private func title(for option: NotchPomodoroOption) -> String {
        switch option {
        case .focus: return text.focus
        case .shortBreak: return text.shortBreak
        case .longBreak: return text.longBreak
        case .longBreakInterval: return text.longBreakInterval
        case .totalSessions: return text.totalSessions
        }
    }

    private func binding(_ option: NotchPomodoroOption) -> Binding<Int> {
        let stored: Binding<Int>
        switch option {
        case .focus: stored = $focusMinutes
        case .shortBreak: stored = $shortBreakMinutes
        case .longBreak: stored = $longBreakMinutes
        case .longBreakInterval: stored = $longBreakInterval
        case .totalSessions: stored = $totalSessions
        }
        let range = option.range
        return Binding(get: { min(range.upperBound, max(range.lowerBound, stored.wrappedValue)) },
                       set: { stored.wrappedValue = $0 })
    }
}

private struct BreakPomodoroClock: View {
    let service: BreaksService
    let session: NotchTimerSession
    let initialMinutes: Int
    @ObservedObject private var window = SettingsWindowVisibility.shared

    var body: some View {
        if session.isRunning && window.isVisible {
            TimelineView(.periodic(from: .now, by: 1)) { _ in
                clock(service.pomodoroRemaining)
            }
        } else {
            clock(session.hasSession ? service.pomodoroRemaining : TimeInterval(initialMinutes * 60))
        }
    }

    private func clock(_ remaining: TimeInterval) -> some View {
        Text(NotchTimerSupport.clockText(remaining))
            .font(.system(size: 30, weight: .medium, design: .rounded))
            .monospacedDigit()
            .foregroundStyle(Brand.accent)
    }
}
