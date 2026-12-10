// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint
// Modifications Copyright (C) 2026 Anglerson

import AppKit
import SwiftUI

/// Settings > Mouse > Mouse button shortcuts: the switch, one row per mapped
/// button with the action it runs, picked from a list of Mac actions or
/// recorded as a combination, and a capture flow that asks for a real press
/// instead of making the user guess button numbers. The Spaces and
/// Mission Control drag (issue #1012) lives at the bottom of the same card,
/// because it hands a button a job the same way and borrows the same capture.
struct MouseButtonShortcutsSection: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var permissions = Permissions.shared
    @ObservedObject private var service = MouseButtonShortcutService.shared
    @AppStorage(DefaultsKey.mouseButtonShortcutsEnabled) private var enabled = false
    @AppStorage(DefaultsKey.mouseSpacesGestureEnabled) private var spacesEnabled = false
    @AppStorage(DefaultsKey.mouseSpacesGestureButton) private var spacesButton = 0
    @AppStorage(DefaultsKey.mouseSpacesGestureFollowsDrag) private var spacesFollowsDrag = false

    @State private var mappings = MouseButtonShortcutSupport.decode(
        UserDefaults.standard.dictionary(forKey: DefaultsKey.mouseButtonShortcuts) as? [String: String])
    /// A button that was just captured and is waiting for its first action.
    /// Nothing persists until an action is chosen, so backing out leaves no
    /// half-made row behind.
    @State private var pendingButton: Int64?
    @State private var capturing = false
    @State private var captureFeedback: String?
    /// The row whose action list is open.
    @State private var pickerButton: Int64?
    @State private var spacesCapturing = false
    @State private var spacesFeedback: String?
    /// Neither permission below has a notification to watch, so both are
    /// read again each time the app comes back from System Settings.
    @State private var inputMonitoring = MouseHIDButtonService.inputMonitoringGranted
    @State private var keyPressesBlocked = MouseHIDButtonService.keyPressesBlocked

    private var text: MouseButtonFeatureStrings { FeatureStrings.mouseButtons(l10n.language) }
    private var actionText: MouseActionStrings { .localized(l10n.language) }
    private var hidText: MouseHIDStrings { .localized(l10n.language) }

    /// A side button the mouse sends as a key has no button number to count,
    /// so it is named after what it sends.
    private func inputName(_ input: Int64) -> String {
        if let usage = MouseHIDSupport.usage(for: input) { return hidText.name(for: usage) }
        return MouseButtonShortcutSupport.buttonName(for: input, strings: text)
    }

    var body: some View {
        SettingsCard(title: text.pageTitle) {
            SettingsRow(symbol: "computermouse.fill", title: text.enableLabel, caption: text.enableCaption) {
                Toggle(text.enableLabel, isOn: $enabled)
                    .labelsHidden()
                    .onChange(of: enabled) { _, on in
                        if !on { stopCapture() }
                        MouseButtonShortcutService.shared.syncWithPreferences()
                        if on, !permissions.accessibility {
                            permissions.requestAccessibility()
                        }
                    }
            }
            if enabled {
                VStack(alignment: .leading, spacing: 10) {
                    if keyPressesBlocked {
                        permissionNote(hidText.postBlocked, button: hidText.openSettings) {
                            _ = CGRequestPostEventAccess()
                            openPrivacyPane("Privacy_Accessibility")
                        }
                    }
                    if mappings.isEmpty, pendingButton == nil {
                        Text(text.emptyCaption)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    ForEach(MouseButtonShortcutSupport.sortedButtons(mappings), id: \.self) { button in
                        mappingRow(button, action: mappings[button])
                    }
                    if let pendingButton {
                        mappingRow(pendingButton, action: nil)
                    }
                    captureRow
                }
                .padding(.leading, settingsRowTextInset)
            }
            Divider()
            SettingsRow(symbol: "rectangle.3.group", title: text.spacesEnableLabel,
                        caption: text.spacesEnableCaption) {
                Toggle(text.spacesEnableLabel, isOn: $spacesEnabled)
                    .labelsHidden()
                    .onChange(of: spacesEnabled) { _, on in
                        if !on {
                            stopSpacesCapture()
                            // The row is gone while this switch is off, so a kept
                            // binding could only act invisibly: it would refuse
                            // the button to shortcut capture, then come back dead
                            // under a shortcut recorded meanwhile.
                            spacesButton = 0
                        }
                        MouseButtonShortcutService.shared.syncWithPreferences()
                        if on, !permissions.accessibility {
                            permissions.requestAccessibility()
                        }
                    }
            }
            if spacesEnabled {
                VStack(alignment: .leading, spacing: 10) {
                    spacesRow
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(text.spacesFollowsDragLabel)
                            Text(text.spacesFollowsDragCaption)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: 12)
                        Toggle(text.spacesFollowsDragLabel, isOn: $spacesFollowsDrag)
                            .labelsHidden()
                    }
                    if !spacesCommandsAreReachable {
                        Text(text.spacesShortcutsOffNote)
                            .font(.caption)
                            .foregroundStyle(.orange)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.leading, settingsRowTextInset)
            }
            // One exception list for one tap: the service checks these apps
            // before both the shortcut and the drag branch, so the list must
            // be reachable while either switch keeps that check deciding.
            if enabled || spacesEnabled {
                MouseExceptionsList(scope: .buttonShortcuts)
            }
        }
        .settingsSectionAnchor(.mouseButtonShortcuts, cornerRadius: 16)
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            refreshInputAccess()
        }
        .onDisappear {
            stopCapture()
            stopSpacesCapture()
        }
    }

    // MARK: - Rows

    private func mappingRow(_ button: Int64, action: MouseButtonAction?) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 8) {
                Text(inputName(button))
                Spacer()
                Button {
                    pickerButton = button
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: action?.symbolName ?? "plus.circle")
                            .accessibilityHidden(true)
                        Text(action?.title(actionText, language: l10n.language) ?? actionText.chooseAction)
                            .lineLimit(1)
                            .truncationMode(.tail)
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .accessibilityHidden(true)
                    }
                    .frame(maxWidth: 210, alignment: .leading)
                }
                .help(String(format: actionText.pickerTitleFormat, inputName(button)))
                .popover(isPresented: pickerBinding(for: button), arrowEdge: .bottom) {
                    MouseButtonActionPicker(
                        buttonName: inputName(button),
                        current: action,
                        recordTitle: text.setShortcutButton,
                        choose: { chosen in
                            pickerButton = nil
                            save(button: button, action: chosen)
                        },
                        chooseApp: {
                            pickerButton = nil
                            MouseButtonAppChooser.choose(prompt: actionText.chooseAppPrompt) { path in
                                save(button: button, action: .openApp(path: path))
                            }
                        })
                }
                Button {
                    remove(button)
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                        .frame(width: 22, height: 22)
                }
                .buttonStyle(.plain)
                .help(text.removeButton)
                .accessibilityLabel(text.removeButton)
            }
            if let action, !action.isReady {
                Text(actionText.unavailableNote)
                    .font(.caption)
                    .foregroundStyle(.orange)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if action != nil, RadialMenuSupport.claimsMouseButton(button) {
                Text(text.rowWheelNote)
                    .font(.caption)
                    .foregroundStyle(.orange)
            }
        }
    }

    private func pickerBinding(for button: Int64) -> Binding<Bool> {
        Binding(get: { pickerButton == button },
                set: { open in
                    if open {
                        pickerButton = button
                    } else if pickerButton == button {
                        pickerButton = nil
                    }
                })
    }

    @ViewBuilder
    private var captureRow: some View {
        if capturing {
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 8) {
                    if service.isRunning {
                        Image(systemName: "circle.dashed")
                            .foregroundStyle(.secondary)
                        Text(text.captureWaiting)
                    } else {
                        Image(systemName: "exclamationmark.circle.fill")
                            .foregroundStyle(.orange)
                        Text(text.captureBlind)
                    }
                    Spacer()
                    Button(text.captureCancel) { stopCapture() }
                }
                if let captureFeedback {
                    Text(captureFeedback)
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
                if inputMonitoring {
                    Text(text.captureHint)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    permissionNote(hidText.monitoringHint, button: hidText.monitoringAllow) {
                        MouseHIDButtonService.requestInputMonitoring()
                        openPrivacyPane("Privacy_ListenEvent")
                    }
                }
            }
            .onReceive(service.$lastInputSeen) { seen in
                handleCapture(seen)
            }
        } else {
            Button {
                startCapture()
            } label: {
                Label(text.addButton, systemImage: "plus")
            }
        }
    }

    /// The bound button, the capture in progress, or the invitation to pick
    /// one. The same capture the shortcut rows use, so the button is named by
    /// pressing it rather than by counting.
    @ViewBuilder
    private var spacesRow: some View {
        if spacesCapturing {
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 8) {
                    if service.isRunning {
                        Image(systemName: "circle.dashed")
                            .foregroundStyle(.secondary)
                        Text(text.spacesCaptureWaiting)
                    } else {
                        Image(systemName: "exclamationmark.circle.fill")
                            .foregroundStyle(.orange)
                        Text(text.captureBlind)
                    }
                    Spacer()
                    Button(text.captureCancel) { stopSpacesCapture() }
                }
                if let spacesFeedback {
                    Text(spacesFeedback)
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }
            .onReceive(service.$lastInputSeen) { seen in
                handleSpacesCapture(seen)
            }
        } else if spacesButton != 0 {
            HStack(spacing: 8) {
                Text(MouseButtonShortcutSupport.buttonName(for: Int64(spacesButton), strings: text))
                Spacer()
                Button {
                    spacesButton = 0
                    MouseButtonShortcutService.shared.syncWithPreferences()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                        .frame(width: 22, height: 22)
                }
                .buttonStyle(.plain)
                .help(text.removeButton)
                .accessibilityLabel(text.removeButton)
            }
        } else {
            Button {
                startSpacesCapture()
            } label: {
                Label(text.spacesPickButton, systemImage: "plus")
            }
        }
    }

    /// Whether the system still has a combination registered for any of the
    /// four commands the drag asks for. With all four switched off there is
    /// nothing left to press, which is worth saying out loud.
    private var spacesCommandsAreReachable: Bool {
        SpaceWindowBridge.spaceShortcut(.left) != nil
            || SpaceWindowBridge.spaceShortcut(.right) != nil
            || SpaceWindowBridge.overviewShortcut(.missionControl) != nil
            || SpaceWindowBridge.overviewShortcut(.appExpose) != nil
    }

    // MARK: - Permissions the side buttons can be waiting on

    private func permissionNote(_ message: String, button: String,
                                action: @escaping () -> Void) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(message)
                .font(.caption)
                .foregroundStyle(.orange)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            Button(button, action: action)
                .controlSize(.small)
        }
    }

    private func openPrivacyPane(_ anchor: String) {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?\(anchor)") else { return }
        NSWorkspace.shared.open(url)
    }

    /// A grant made in System Settings takes effect on the way back: the
    /// service opens the mouse then, with no relaunch.
    private func refreshInputAccess() {
        keyPressesBlocked = MouseHIDButtonService.keyPressesBlocked
        let granted = MouseHIDButtonService.inputMonitoringGranted
        guard granted != inputMonitoring else { return }
        inputMonitoring = granted
        MouseButtonShortcutService.shared.syncWithPreferences()
    }

    // MARK: - Capture

    private func startCapture() {
        stopSpacesCapture()
        captureFeedback = nil
        capturing = true
        MouseButtonShortcutService.shared.setCapturing(true)
        if !permissions.accessibility {
            permissions.requestAccessibility()
        }
    }

    private func stopCapture() {
        guard capturing else { return }
        capturing = false
        captureFeedback = nil
        MouseButtonShortcutService.shared.setCapturing(false)
    }

    private func handleCapture(_ seen: Int64?) {
        guard capturing, let seen else { return }
        if !MouseButtonShortcutSupport.canMap(seen) {
            captureFeedback = text.captureUnsupported
        } else if RadialMenuSupport.claimsMouseButton(seen) {
            captureFeedback = text.captureWheel
        } else if mappings[seen] != nil || pendingButton == seen
                    || (spacesEnabled && Int64(spacesButton) == seen) {
            captureFeedback = text.captureExists
        } else {
            pendingButton = seen
            stopCapture()
            // The list opens on the new row once that row exists.
            DispatchQueue.main.async { pickerButton = seen }
        }
    }

    private func startSpacesCapture() {
        stopCapture()
        spacesFeedback = nil
        spacesCapturing = true
        MouseButtonShortcutService.shared.setCapturing(true, forSpacesGesture: true)
        if !permissions.accessibility {
            permissions.requestAccessibility()
        }
    }

    private func stopSpacesCapture() {
        guard spacesCapturing else { return }
        spacesCapturing = false
        spacesFeedback = nil
        MouseButtonShortcutService.shared.setCapturing(false)
    }

    /// The drag needs a button that can be held and moved, and one no other
    /// mouse feature is already answering for. A refusal explains itself
    /// instead of leaving the press looking ignored.
    private func handleSpacesCapture(_ seen: Int64?) {
        guard spacesCapturing, let seen else { return }
        if !MouseSpacesGestureSupport.canBind(seen) {
            spacesFeedback = text.spacesCaptureUnsupported
        } else if RadialMenuSupport.claimsMouseButton(seen) {
            spacesFeedback = text.captureWheel
        } else if mappings[seen] != nil || pendingButton == seen {
            spacesFeedback = text.spacesCaptureExists
        } else {
            // Set before the capture ends, so the sync that ends it already
            // sees the new button.
            spacesButton = Int(seen)
            stopSpacesCapture()
        }
    }

    // MARK: - Persistence

    private func save(button: Int64, action: MouseButtonAction) {
        mappings[button] = action
        if pendingButton == button { pendingButton = nil }
        persist()
    }

    private func remove(_ button: Int64) {
        if pickerButton == button { pickerButton = nil }
        if pendingButton == button {
            pendingButton = nil
            return
        }
        mappings.removeValue(forKey: button)
        persist()
    }

    private func persist() {
        UserDefaults.standard.set(MouseButtonShortcutSupport.encode(mappings),
                                  forKey: DefaultsKey.mouseButtonShortcuts)
        MouseButtonShortcutService.shared.syncWithPreferences()
    }
}
