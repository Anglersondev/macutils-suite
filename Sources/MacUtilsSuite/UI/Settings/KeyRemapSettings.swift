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
    @State private var specialInputGranted = MouseHIDButtonService.inputMonitoringGranted
    @AppStorage(DefaultsKey.keyRemapEnabled) private var enabled = false
    @State private var rows: [Row] = KeyRemapSettings.savedRows()
    @State private var note: String?
    @State private var visualSource: GlobalShortcut?
    @State private var picker: PickerTarget?
    @State private var recordingSpecialKey = false
    @State private var showsVisualKeyboard = true

    private enum PickerTarget: Equatable {
        case visual
        case row(UUID)
    }

    private var text: KeyRemapStrings { .localized(l10n.language) }
    private var actionText: MouseActionStrings { .localized(l10n.language) }
    private var portuguese: Bool { l10n.language == .ptBR }
    private var postAccessText: MouseHIDStrings { .localized(l10n.language) }

    var body: some View {
        Form {
            Section {
                Toggle(text.enableLabel, isOn: $enabled)
                    .onChange(of: enabled) { _, value in
                        if !value {
                            visualSource = nil
                            picker = nil
                            endSpecialCapture()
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
                if enabled, service.isRunning, rows.contains(where: { $0.target != nil }), !recordingSpecialKey {
                    if service.isPausedForSettings {
                        HStack {
                            Label(text.pausedNote, systemImage: "pause.circle")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 12)
                            Button(portuguese ? "Fechar e testar" : "Close and test") {
                                (NSApp.keyWindow as? SettingsWindow)?.performClose(nil)
                            }
                            .help(portuguese ? "Fecha os Ajustes para testar o atalho no teclado."
                                             : "Closes Settings so you can try the shortcut on your keyboard.")
                        }
                    } else {
                        Label(text.activeNow, systemImage: "checkmark.circle.fill")
                            .font(.caption)
                            .foregroundStyle(.green)
                    }
                }
            }

            Section {
                detector
                if !specialInputGranted {
                    HStack {
                        Text(portuguese ? "Teclas especiais podem precisar de Monitoramento de Entrada."
                                        : "Special keys may need Input Monitoring.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Button(postAccessText.monitoringAllow) {
                            MouseHIDButtonService.requestInputMonitoring()
                            specialInputGranted = MouseHIDButtonService.inputMonitoringGranted
                            service.syncWithPreferences()
                        }
                    }
                }
            }
            .disabled(!enabled)

            Section {
                DisclosureGroup(text.visualKeyboard, isExpanded: $showsVisualKeyboard) {
                    VStack(alignment: .leading, spacing: 10) {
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
                    .padding(.top, 8)
                }
            }
            .disabled(!enabled || recordingSpecialKey)

            Section(portuguese ? "Mapeamentos" : "Mappings") {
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
                if rows.contains(where: { row in
                    if case .hid = row.source { return true }
                    return false
                }) {
                    Text(l10n.language == .ptBR
                         ? "Algumas teclas especiais ainda podem executar a função original do macOS."
                         : "Some special keys may also perform their original macOS action.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .disabled(!enabled || recordingSpecialKey)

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
            if !running { endSpecialCapture() }
        }
        .onDisappear(perform: endSpecialCapture)
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didResignActiveNotification)) { _ in
            endSpecialCapture()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            specialInputGranted = MouseHIDButtonService.inputMonitoringGranted
        }
    }

    private var detector: some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: recordingSpecialKey ? "waveform" : "keyboard.badge.ellipsis")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Brand.accent)
                .frame(width: 36, height: 36)
                .background(Brand.accent.opacity(0.11), in: RoundedRectangle(cornerRadius: 9))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(recordingSpecialKey ? l10n.s.shortcutPressKeys
                                         : (portuguese ? "Detectar tecla" : "Detect key"))
                    .font(.headline)
                Text(portuguese ? "Grave o sinal real da tecla, com ou sem Fn. Exemplo: Fn + F8."
                                : "Record the key's actual signal, with or without Fn. For example, Fn + F8.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
            if recordingSpecialKey {
                Button(l10n.s.mediaCancel, action: endSpecialCapture)
            } else {
                Button(action: beginSpecialCapture) {
                    Label(portuguese ? "Detectar" : "Detect", systemImage: "record.circle")
                }
                .buttonStyle(.borderedProminent)
                .tint(Brand.accent)
            }
        }
        .padding(.vertical, 4)
    }

    private func ruleRow(_ row: Row) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 8) {
                if let source = row.source, source.key == nil {
                    Label(inputTitle(source), systemImage: "waveform")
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
        case .hid(let usage):
            switch (usage.page, usage.usage) {
            case (MouseHIDSupport.consumerPage, 0x221): return l10n.language == .ptBR ? "Busca" : "Search"
            case (MouseHIDSupport.consumerPage, 0x224): return actionText.title(for: .back)
            case (MouseHIDSupport.consumerPage, 0x225): return actionText.title(for: .forward)
            case (MouseHIDSupport.consumerPage, 0xCF): return l10n.language == .ptBR ? "Ditado" : "Dictation"
            case (MouseHIDSupport.consumerPage, 0x29D): return "Emoji"
            case (MouseHIDSupport.consumerPage, 0x65): return l10n.language == .ptBR ? "Captura" : "Screenshot"
            default:
                let code = String(format: "%04X:%04X", usage.page, usage.usage)
                return l10n.language == .ptBR ? "Tecla especial \(code)" : "Special key \(code)"
            }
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

    private func beginSpecialCapture() {
        note = nil
        recordingSpecialKey = service.beginSpecialCapture { source in
            guard recordingSpecialKey else { return }
            recordingSpecialKey = false
            if let existing = rows.first(where: { $0.source == source }) {
                picker = .row(existing.id)
            } else {
                let row = Row(source: source)
                rows.append(row)
                picker = .row(row.id)
            }
        }
        if !recordingSpecialKey { note = l10n.s.permissionRequired }
    }

    private func endSpecialCapture() {
        guard recordingSpecialKey else { return }
        service.endSpecialCapture()
        recordingSpecialKey = false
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
