// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import Carbon.HIToolbox
import SwiftUI

/// Rules share the same storage whether they are recorded on the hardware
/// keyboard or picked on screen.
struct KeyRemapSettings: View {
    /// A row on screen. It becomes a saved rule once both sides are set, so
    /// backing out of a half-made row leaves nothing behind.
    private struct Row: Identifiable {
        let id = UUID()
        var source: KeyRemapSource?
        var target: MouseButtonAction?
    }

    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var permissions = Permissions.shared
    @ObservedObject private var service = KeyRemapService.shared
    @AppStorage(DefaultsKey.keyRemapPebbleF4) private var pebbleF4 = true
    @State private var pebbleInputGranted = MouseHIDButtonService.inputMonitoringGranted
    @AppStorage(DefaultsKey.keyRemapEnabled) private var enabled = false
    @State private var rows: [Row] = KeyRemapSettings.savedRows()
    @State private var note: String?
    @State private var visualSource: GlobalShortcut?
    @State private var picker: PickerTarget?
    @State private var recordingMedia = false

    private enum PickerTarget: Equatable {
        case visual
        case row(UUID)
    }

    private var text: KeyRemapStrings { .localized(l10n.language) }
    private var actionText: MouseActionStrings { .localized(l10n.language) }
    private var postAccessText: MouseHIDStrings { .localized(l10n.language) }

    var body: some View {
        Form {
            Section {
                Toggle(text.enableLabel, isOn: $enabled)
                    .onChange(of: enabled) { _, value in
                        if !value {
                            visualSource = nil
                            picker = nil
                            endMediaCapture()
                        }
                        service.syncWithPreferences()
                        if value, !permissions.accessibility {
                            DispatchQueue.main.async {
                                guard enabled, !permissions.accessibility else { return }
                                // The shared request already opens System Settings.
                                permissions.requestAccessibility()
                            }
                        }
                    }
                Text(text.enableCaption)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if enabled, service.isRunning {
                    Label(text.activeNow, systemImage: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(.green)
                }
            }

            if enabled {
                Section("Logitech Pebble K380s") {
                    let portuguese = l10n.language == .ptBR
                    let f4 = GlobalShortcut(keyCode: PebbleFunctionKey.destination, modifiers: [])
                    Toggle(portuguese ? "Usar F4 sem Fn" : "Use F4 without Fn", isOn: $pebbleF4)
                        .onChange(of: pebbleF4) { _, _ in service.syncWithPreferences() }
                    if let target = rows.first(where: { $0.source == .key(f4) })?.target {
                        Label("F4  →  " + target.title(actionText, language: l10n.language),
                              systemImage: "keyboard")
                            .font(.caption)
                    }
                    Button("F4  →  " + actionText.title(for: .missionControl)) {
                        pebbleF4 = true
                        assign(.system(.missionControl), to: f4)
                    }
                    Text(portuguese
                         ? "A tecla da Mesa segue a regra de F4. Se o F11 enviar o mesmo sinal, ele também seguirá essa regra."
                         : "The desktop key follows the F4 rule. F11 follows it too if the keyboard sends the same signal.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if pebbleF4, !pebbleInputGranted {
                        Button(postAccessText.monitoringAllow) {
                            MouseHIDButtonService.requestInputMonitoring()
                            pebbleInputGranted = MouseHIDButtonService.inputMonitoringGranted
                            service.syncWithPreferences()
                        }
                    }
                }
            }

            Section(text.visualKeyboard) {
                HStack {
                    Text(visualSource.map { "\($0.displayString)  →  \(text.newPlaceholder)" }
                         ?? text.originalPlaceholder)
                        .foregroundStyle(.secondary)
                    Spacer()
                    if let source = visualSource {
                        actionButton(for: .visual, source: .key(source),
                                     current: rows.first { $0.source == .key(source) }?.target) {
                            assign($0, to: source)
                        }
                        Button(l10n.s.mediaCancel) { visualSource = nil }
                            .controlSize(.small)
                    }
                }
                KeyRemapVisualKeyboard(source: visualSource,
                                       mapped: Set(rows.compactMap { $0.target == nil ? nil : $0.source?.key }),
                                       pick: pickVisualKey)
            }
            .disabled(!enabled)

            Section {
                if rows.isEmpty {
                    Text(text.emptyCaption)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                ForEach(rows) { row in
                    ruleRow(row)
                }
                if let note {
                    Text(note)
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
                Button {
                    note = nil
                    rows.append(Row())
                } label: {
                    Label(text.addButton, systemImage: "plus")
                }
                if recordingMedia {
                    HStack {
                        Label(l10n.s.shortcutPressKeys, systemImage: "keyboard")
                            .foregroundStyle(Brand.accent)
                        Spacer()
                        Button(l10n.s.mediaCancel, action: endMediaCapture)
                    }
                } else {
                    Button(action: beginMediaCapture) {
                        Label(l10n.language == .ptBR ? "Gravar tecla especial…" : "Record special key…",
                              systemImage: "waveform")
                    }
                    .help(l10n.language == .ptBR
                          ? "Para teclas multimídia que o macOS recebe como controles do sistema."
                          : "For media keys macOS receives as system controls.")
                }
                if !rows.isEmpty {
                    Text(text.pausedNote)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .disabled(!enabled)


            Section {
                Text(text.modifiersNote)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button(text.openKeyboardSettings) {
                    guard let url = URL(string: "x-apple.systempreferences:com.apple.Keyboard-Settings.extension")
                    else { return }
                    NSWorkspace.shared.open(url)
                }
            }

            if enabled, !permissions.accessibility {
                Section(l10n.s.permissionRequired) {
                    PermissionRow(kind: .accessibility)
                }
            } else if enabled, service.actionsNeedPostAccess {
                Section(l10n.s.permissionRequired) {
                    Text(postAccessText.postBlocked)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Button(postAccessText.openSettings) {
                        _ = CGRequestPostEventAccess()
                        permissions.openAccessibilitySettings()
                    }
                }
            }
        }
        .formStyle(.grouped)
        .onChange(of: service.isRunning) { _, running in
            if !running { endMediaCapture() }
        }
        .onDisappear(perform: endMediaCapture)
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didResignActiveNotification)) { _ in
            endMediaCapture()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            pebbleInputGranted = MouseHIDButtonService.inputMonitoringGranted
        }
    }

    private func ruleRow(_ row: Row) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 8) {
                if case .media(let code) = row.source {
                    Label(inputTitle(.media(code)), systemImage: "waveform")
                        .font(.caption)
                        .frame(width: 150)
                } else {
                    ShortcutRecorderButton(
                        shortcut: row.source?.key ?? GlobalShortcut.keepAwakeDefault,
                        isEnabled: enabled,
                        waitingTitle: l10n.s.shortcutPressKeys,
                        requiresModifier: false,
                        emptyTitle: row.source == nil ? text.originalPlaceholder : nil,
                        invalidAction: { note = l10n.s.shortcutInvalid },
                        captureAction: { setSource(.key($0), for: row.id) })
                        .frame(width: 150)
                }
                Image(systemName: "arrow.right")
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
                actionButton(for: .row(row.id), source: row.source, current: row.target) {
                    setAction($0, for: row.id)
                }
                Spacer(minLength: 8)
                Button {
                    remove(row.id)
                } label: {
                    Image(systemName: "trash")
                }
                .buttonStyle(.borderless)
                .help(text.removeButton)
                .accessibilityLabel(text.removeButton)
            }
            if let target = row.target, !target.isReady {
                Text(actionText.unavailableNote)
                    .font(.caption)
                    .foregroundStyle(.orange)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func actionButton(for target: PickerTarget, source: KeyRemapSource?,
                              current: MouseButtonAction?,
                              choose: @escaping (MouseButtonAction) -> Void) -> some View {
        let inputName = source.map(inputTitle) ?? text.originalPlaceholder
        let label = current?.title(actionText, language: l10n.language) ?? actionText.chooseAction
        return Button {
            picker = target
        } label: {
            HStack(spacing: 6) {
                Label(label, systemImage: current?.symbolName ?? "plus.circle")
                    .lineLimit(1)
                Image(systemName: "chevron.up.chevron.down")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
        }
        .help(String(format: actionText.pickerTitleFormat, inputName))
        .popover(isPresented: Binding(
            get: { picker == target },
            set: { if !$0, picker == target { picker = nil } }
        ), arrowEdge: .bottom) {
            MouseButtonActionPicker(
                inputName: inputName,
                current: current,
                recordTitle: text.newPlaceholder,
                requiresShortcutModifier: false,
                choose: { action in
                    picker = nil
                    choose(action)
                },
                chooseApp: {
                    picker = nil
                    MouseButtonAppChooser.choose(prompt: actionText.chooseAppPrompt) { path in
                        choose(.openApp(path: path))
                    }
                })
        }
    }

    private func inputTitle(_ source: KeyRemapSource) -> String {
        switch source {
        case .key(let shortcut):
            return shortcut.displayString
        case .media(let code):
            let action: MouseSystemAction?
            switch code {
            case 0: action = .volumeUp
            case 1: action = .volumeDown
            case 7: action = .mute
            case 16: action = .playPause
            case 17, 19: action = .nextTrack
            case 18, 20: action = .previousTrack
            default: action = nil
            }
            return action.map { actionText.title(for: $0) }
                ?? (l10n.language == .ptBR ? "Tecla especial \(code)" : "Special key \(code)")
        }
    }

    private func beginMediaCapture() {
        note = nil
        recordingMedia = service.beginMediaCapture { code in
            guard recordingMedia else { return }
            recordingMedia = false
            let source = KeyRemapSource.media(code)
            guard !rows.contains(where: { $0.source == source }) else {
                note = text.duplicateNote
                return
            }
            rows.append(Row(source: source))
        }
        if !recordingMedia { note = l10n.s.permissionRequired }
    }

    private func endMediaCapture() {
        guard recordingMedia else { return }
        service.endMediaCapture()
        recordingMedia = false
    }

    // MARK: - Editing

    private func pickVisualKey(_ key: GlobalShortcut) {
        guard let source = visualSource else {
            visualSource = key
            note = nil
            return
        }
        guard key != source else { return }
        assign(.shortcut(key), to: source)
    }

    private func assign(_ action: MouseButtonAction, to source: GlobalShortcut) {
        visualSource = nil
        if let existing = rows.first(where: { $0.source == .key(source) }) {
            setAction(action, for: existing.id)
        } else {
            rows.append(Row(source: .key(source), target: action))
            persist()
        }
    }

    private func setSource(_ shortcut: KeyRemapSource, for id: UUID) {
        guard let index = rows.firstIndex(where: { $0.id == id }) else { return }
        note = nil
        guard !rows.contains(where: { $0.id != id && $0.source == shortcut }) else {
            note = text.duplicateNote
            return
        }
        rows[index].source = shortcut
        persist()
    }

    private func setAction(_ action: MouseButtonAction, for id: UUID) {
        guard let index = rows.firstIndex(where: { $0.id == id }) else { return }
        note = nil
        rows[index].target = action
        persist()
    }

    private func remove(_ id: UUID) {
        note = nil
        rows.removeAll { $0.id == id }
        persist()
    }

    private func persist() {
        let rules = rows.compactMap { row -> KeyRemapRule? in
            guard let source = row.source, let target = row.target else { return nil }
            return KeyRemapRule(source: source, target: target)
        }
        UserDefaults.standard.set(KeyRemapSupport.encode(rules), forKey: DefaultsKey.keyRemapRules)
        KeyRemapService.shared.syncWithPreferences()
    }

    private static func savedRows() -> [Row] {
        let raw = UserDefaults.standard.dictionary(forKey: DefaultsKey.keyRemapRules) as? [String: String]
        return KeyRemapSupport.decode(raw).map { Row(source: $0.source, target: $0.target) }
    }
}


private struct KeyRemapVisualKeyboard: View {
    private struct Cap: Identifiable {
        let shortcut: GlobalShortcut
        let label: String
        var id: Int64 { shortcut.keyCode }
    }

    let source: GlobalShortcut?
    let mapped: Set<GlobalShortcut>
    let pick: (GlobalShortcut) -> Void
    @State private var rows = Self.localizedRows()

    var body: some View {
        VStack(spacing: 4) {
            ForEach(rows.indices, id: \.self) { index in
                HStack(spacing: 4) {
                    ForEach(rows[index]) { key in
                        let selected = source == key.shortcut
                        let hasRule = mapped.contains(key.shortcut)
                        Button { pick(key.shortcut) } label: {
                            Text(key.label)
                                .font(.caption.weight(.medium))
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                                .frame(minWidth: key.id == Int64(kVK_Space) ? 80 : nil,
                                       maxWidth: .infinity, minHeight: 30)
                                .foregroundStyle(selected ? Color.white
                                                 : hasRule ? Brand.accent : Color.primary)
                                .background(selected ? Brand.accent
                                            : hasRule ? Brand.accent.opacity(0.13)
                                            : Color(nsColor: .controlBackgroundColor),
                                            in: RoundedRectangle(cornerRadius: 5))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 5)
                                        .strokeBorder(.primary.opacity(0.13))
                                }
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .disabled(selected)
                        .accessibilityAddTraits(selected ? .isSelected : [])
                    }
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: GlobalShortcut.keyboardLayoutDidChange)) { _ in
            rows = Self.localizedRows()
        }
    }

    private static func localizedRows() -> [[Cap]] {
        let codes = [
            [kVK_Escape, kVK_F1, kVK_F2, kVK_F3, kVK_F4, kVK_F5, kVK_F6,
             kVK_F7, kVK_F8, kVK_F9, kVK_F10, kVK_F11, kVK_F12],
            [kVK_ANSI_Grave, kVK_ANSI_1, kVK_ANSI_2, kVK_ANSI_3, kVK_ANSI_4, kVK_ANSI_5,
             kVK_ANSI_6, kVK_ANSI_7, kVK_ANSI_8, kVK_ANSI_9, kVK_ANSI_0, kVK_ANSI_Minus,
             kVK_ANSI_Equal, kVK_Delete],
            [kVK_Tab, kVK_ANSI_Q, kVK_ANSI_W, kVK_ANSI_E, kVK_ANSI_R, kVK_ANSI_T,
             kVK_ANSI_Y, kVK_ANSI_U, kVK_ANSI_I, kVK_ANSI_O, kVK_ANSI_P,
             kVK_ANSI_LeftBracket, kVK_ANSI_RightBracket, kVK_ANSI_Backslash],
            [kVK_ANSI_A, kVK_ANSI_S, kVK_ANSI_D, kVK_ANSI_F, kVK_ANSI_G, kVK_ANSI_H,
             kVK_ANSI_J, kVK_ANSI_K, kVK_ANSI_L, kVK_ANSI_Semicolon, kVK_ANSI_Quote, kVK_Return],
            [kVK_ISO_Section, kVK_ANSI_Z, kVK_ANSI_X, kVK_ANSI_C, kVK_ANSI_V, kVK_ANSI_B,
             kVK_ANSI_N, kVK_ANSI_M, kVK_ANSI_Comma, kVK_ANSI_Period, kVK_ANSI_Slash,
             kVK_JIS_Underscore, kVK_JIS_Yen],
            [kVK_Space, kVK_Home, kVK_End, kVK_PageUp, kVK_PageDown, kVK_ForwardDelete,
             kVK_LeftArrow, kVK_UpArrow, kVK_DownArrow, kVK_RightArrow],
        ]
        return codes.map { row in
            row.compactMap { code in
                let shortcut = GlobalShortcut(keyCode: Int64(code), modifiers: [])
                guard shortcut.hasPrintableKey, let label = shortcut.keyCaps.last else { return nil }
                return Cap(shortcut: shortcut, label: label)
            }
        }
    }
}
