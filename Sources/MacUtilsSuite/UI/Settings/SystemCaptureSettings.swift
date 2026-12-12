// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import SwiftUI

/// Mac screenshots, supercharged, on the screen capture page.
struct SystemCaptureSettingsSection: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var service = SystemCaptureService.shared
    @AppStorage(DefaultsKey.systemCapturesHideThumbnail) private var hideThumbnail = true
    @AppStorage(DefaultsKey.systemCapturesTemporaryImages) private var temporaryImages = true
    @AppStorage(DefaultsKey.systemCapturesDismissAfter) private var dismissAfter = 8

    private var strings: SystemCaptureStrings { SystemCaptureStrings.localized(l10n.language) }
    private var menuStrings: CaptureMenuStrings { CaptureMenuStrings.localized(l10n.language) }

    /// macOS keeps the ⇧⌘3, ⇧⌘4 and ⇧⌘5 keys under Keyboard Shortcuts in the
    /// Keyboard pane. Changing them there keeps every system tool in step.
    static func openKeyboardShortcuts() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.Keyboard-Settings.extension")
        else { return }
        NSWorkspace.shared.open(url)
    }

    var body: some View {
        Section {
            Text(strings.howTo)
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            LabeledContent(strings.folder) {
                HStack(spacing: 8) {
                    Text(service.folder.map { ($0.path as NSString).abbreviatingWithTildeInPath } ?? "–")
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                    Button(strings.openFolder) { service.revealFolder() }
                        .disabled(service.folder == nil)
                }
            }
            Toggle(SystemCaptureStrings.temporaryImages(l10n.language), isOn: $temporaryImages)
            Toggle(strings.hideThumbnail, isOn: $hideThumbnail)
                .onChange(of: hideThumbnail) { _, _ in service.syncWithPreferences() }
            Text(strings.hideThumbnailCaption)
                .font(.caption)
                .foregroundStyle(.secondary)
            Picker(strings.dismissAfter, selection: $dismissAfter) {
                ForEach([5, 8, 15, 30], id: \.self) { seconds in
                    Text(String(format: strings.secondsFormat,
                                locale: Locale(identifier: l10n.language.rawValue), seconds))
                        .tag(seconds)
                }
                Text(strings.never).tag(0)
            }
            LabeledContent {
                Button(menuStrings.changeShortcuts) { Self.openKeyboardShortcuts() }
            } label: {
                Text(menuStrings.nativeShortcutsTitle)
                Text(menuStrings.nativeShortcutsCaption)
            }
        } header: {
            Text(strings.title)
        }
        .settingsFormSectionAnchor(.systemCaptures)
        .onAppear { service.syncWithPreferences() }
    }
}
