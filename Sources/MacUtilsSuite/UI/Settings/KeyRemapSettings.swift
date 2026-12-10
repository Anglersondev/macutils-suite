// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import SwiftUI

/// Settings > Key remapping: one row per rule, each made by pressing the key
/// to change and then the key or shortcut it should become. No codes, no
/// lists to pick from.
struct KeyRemapSettings: View {
    /// A row on screen. It becomes a saved rule once both sides are set, so
    /// backing out of a half-made row leaves nothing behind.
    private struct Row: Identifiable {
        let id = UUID()
        var source: GlobalShortcut?
        var target: GlobalShortcut?
    }

    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var permissions = Permissions.shared
    @ObservedObject private var service = KeyRemapService.shared
    @AppStorage(DefaultsKey.keyRemapEnabled) private var enabled = false
    @State private var rows: [Row] = KeyRemapSettings.savedRows()
    @State private var note: String?

    private var text: KeyRemapStrings { .localized(l10n.language) }

    var body: some View {
        Form {
            Section(text.pageTitle) {
                Toggle(text.enableLabel, isOn: $enabled)
                    .onChange(of: enabled) { _, value in
                        KeyRemapService.shared.syncWithPreferences()
                        guard value, !permissions.accessibility else { return }
                        permissions.requestAccessibility()
                        permissions.openAccessibilitySettings()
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
            }
        }
        .formStyle(.grouped)
    }

    private func ruleRow(_ row: Row) -> some View {
        HStack(spacing: 8) {
            recorder(row, isSource: true)
                .frame(width: 150)
            Image(systemName: "arrow.right")
                .foregroundStyle(.secondary)
            recorder(row, isSource: false)
                .frame(width: 170)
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
    }

    private func recorder(_ row: Row, isSource: Bool) -> some View {
        let value = isSource ? row.source : row.target
        return ShortcutRecorderButton(
            shortcut: value ?? GlobalShortcut.keepAwakeDefault,
            isEnabled: enabled,
            waitingTitle: l10n.s.shortcutPressKeys,
            requiresModifier: false,
            emptyTitle: value == nil ? (isSource ? text.originalPlaceholder : text.newPlaceholder) : nil,
            invalidAction: { note = l10n.s.shortcutInvalid },
            captureAction: { set($0, for: row.id, isSource: isSource) })
    }

    // MARK: - Editing

    private func set(_ shortcut: GlobalShortcut, for id: UUID, isSource: Bool) {
        guard let index = rows.firstIndex(where: { $0.id == id }) else { return }
        note = nil
        if isSource {
            guard !rows.contains(where: { $0.id != id && $0.source == shortcut }) else {
                note = text.duplicateNote
                return
            }
            rows[index].source = shortcut
        } else {
            rows[index].target = shortcut
        }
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
