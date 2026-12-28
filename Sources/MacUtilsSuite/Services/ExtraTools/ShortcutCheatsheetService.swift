// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import Carbon.HIToolbox
import SwiftUI

/// The shortcut cheat sheet: hold Command for a moment and every keyboard
/// shortcut of the app in front shows in one sheet; let go and it is gone.
/// Its own shortcut, or the panel's tile, pins the sheet until Esc or a click.
///
/// Light on purpose: while the hold is on, the only thing running is one
/// modifier-key monitor. The menus are read once the hold is long enough,
/// away from the main thread, and the sheet is torn down when it closes.
final class ShortcutCheatsheetService: ObservableObject {
    static let shared = ShortcutCheatsheetService()
    private(set) static var isLoaded = false

    @Published private(set) var shortcutRegistrationFailed = false

    private typealias Support = ShortcutCheatsheetSupport

    private let hotkey = QuickToolHotkey(id: 94)
    private var globalFlagsMonitor: Any?
    private var localFlagsMonitor: Any?
    /// Whether Accessibility was granted when the monitors were added. A
    /// global monitor added before the grant never hears a key, so a change
    /// in either direction adds them again.
    private var monitorsTrusted = false
    /// Keys and clicks during a hold, which mean a shortcut is being used.
    private var holdMonitors: [Any] = []
    /// Esc and outside clicks while the sheet is pinned.
    private var pinnedMonitors: [Any] = []
    private var activationObserver: NSObjectProtocol?
    private var pendingShow: DispatchWorkItem?
    private var panel: CheatsheetPanel?
    private var isPinned = false
    private var showingByHold = false
    private var loadToken = 0
    private var targetPID: pid_t = 0
    private var cached: (pid: pid_t, loadedAt: Date, sections: [Support.Section])?

    private init() {
        Self.isLoaded = true
        hotkey.onPress = { [weak self] in self?.toggle() }
    }

    static func syncWithPreferences() {
        guard AppFeature.shortcutCheatsheet.isAvailable || isLoaded else { return }
        shared.sync()
    }

    private func sync() {
        let available = AppFeature.shortcutCheatsheet.isAvailable
        let defaults = UserDefaults.standard
        let role = GlobalShortcutRole.shortcutCheatsheet
        let shortcutOn = available && defaults.bool(forKey: DefaultsKey.shortcutCheatsheetShortcutEnabled)
        shortcutRegistrationFailed = !hotkey.sync(enabled: shortcutOn, shortcut: role.savedShortcut,
                                                  storageKey: role.storageKey)
        if available && defaults.bool(forKey: DefaultsKey.shortcutCheatsheetHoldEnabled) {
            let trusted = AXIsProcessTrusted()
            if globalFlagsMonitor != nil, trusted != monitorsTrusted { stopWatchingCommand() }
            monitorsTrusted = trusted
            startWatchingCommand()
        } else {
            stopWatchingCommand()
        }
        if !available {
            close()
            cached = nil
        }
    }

    // MARK: Holding Command

    private func startWatchingCommand() {
        guard globalFlagsMonitor == nil else { return }
        globalFlagsMonitor = NSEvent.addGlobalMonitorForEvents(matching: .flagsChanged) { [weak self] event in
            self?.modifiersChanged(event.modifierFlags)
        }
        localFlagsMonitor = NSEvent.addLocalMonitorForEvents(matching: .flagsChanged) { [weak self] event in
            self?.modifiersChanged(event.modifierFlags)
            return event
        }
    }

    private func stopWatchingCommand() {
        if let globalFlagsMonitor { NSEvent.removeMonitor(globalFlagsMonitor) }
        if let localFlagsMonitor { NSEvent.removeMonitor(localFlagsMonitor) }
        globalFlagsMonitor = nil
        localFlagsMonitor = nil
        if showingByHold { close() } else { cancelHold() }
    }

    private func modifiersChanged(_ flags: NSEvent.ModifierFlags) {
        let held = flags.intersection([.command, .option, .control, .shift])
        if held == .command {
            guard !isPinned, !showingByHold, pendingShow == nil else { return }
            beginHold()
        } else if showingByHold {
            close()
        } else {
            cancelHold()
        }
    }

    private func beginHold() {
        let delay = Support.sanitizedDelay(
            UserDefaults.standard.double(forKey: DefaultsKey.shortcutCheatsheetHoldDelay))
        let began = ProcessInfo.processInfo.systemUptime
        let work = DispatchWorkItem { [weak self] in
            guard let self else { return }
            self.pendingShow = nil
            let held = ProcessInfo.processInfo.systemUptime - began
            guard Support.holdWasUndisturbed(for: held, sinceLastInput: Self.secondsSinceLastInput()) else {
                self.cancelHold()
                return
            }
            self.present(pinned: false)
        }
        pendingShow = work
        let mask: NSEvent.EventTypeMask = [.keyDown, .leftMouseDown, .rightMouseDown, .otherMouseDown]
        if let monitor = NSEvent.addGlobalMonitorForEvents(matching: mask, handler: { [weak self] _ in
            self?.interruptHold()
        }) {
            holdMonitors.append(monitor)
        }
        if let monitor = NSEvent.addLocalMonitorForEvents(matching: mask, handler: { [weak self] event in
            self?.interruptHold()
            return event
        }) {
            holdMonitors.append(monitor)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: work)
    }

    /// Keys and clicks as the hardware reported them, before any event tap.
    private static func secondsSinceLastInput() -> TimeInterval {
        [CGEventType.keyDown, .leftMouseDown, .rightMouseDown, .otherMouseDown].map {
            CGEventSource.secondsSinceLastEventType(.hidSystemState, eventType: $0)
        }.min() ?? .infinity
    }

    /// ⌘ and a key, or ⌘ and a click: a shortcut in use, not a request for the sheet.
    private func interruptHold() {
        if showingByHold { close() } else { cancelHold() }
    }

    private func cancelHold() {
        pendingShow?.cancel()
        pendingShow = nil
        removeMonitors(&holdMonitors)
    }

    // MARK: Showing

    func toggle() {
        if panel != nil || isPinned || showingByHold {
            close()
        } else {
            present(pinned: true)
        }
    }

    func show() {
        guard panel == nil, !isPinned else { return }
        if showingByHold { close() }
        present(pinned: true)
    }

    private func present(pinned: Bool) {
        guard AppFeature.shortcutCheatsheet.isAvailable else { return }
        let strings = ShortcutCheatsheetStrings.localized(L10n.shared.language)
        guard AXIsProcessTrusted() else {
            if pinned { QuickToolHUD.show(icon: "command.square", message: strings.needsAccessibility) }
            cancelHold()
            return
        }
        guard let target = Self.targetApplication() else {
            cancelHold()
            return
        }
        if pinned {
            isPinned = true
            cancelHold()
        } else {
            showingByHold = true
        }
        loadToken += 1
        let token = loadToken
        let pid = target.processIdentifier
        targetPID = pid
        if let cached, cached.pid == pid, Date().timeIntervalSince(cached.loadedAt) < 20 {
            showSheet(sections: cached.sections, app: target, emptyText: strings.empty)
            return
        }
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let entries = CommandBarMenus.items(for: pid).map {
                Support.Entry(menu: $0.path.first ?? "", title: $0.title, keys: $0.shortcut)
            }
            let sections = Support.sections(from: entries)
            DispatchQueue.main.async {
                guard let self, token == self.loadToken, self.isPinned || self.showingByHold else { return }
                self.cached = (pid, Date(), sections)
                self.showSheet(sections: sections, app: target, emptyText: strings.empty)
            }
        }
    }

    private func showSheet(sections: [Support.Section], app: NSRunningApplication, emptyText: String) {
        let mouse = NSEvent.mouseLocation
        guard let screen = NSScreen.screens.first(where: { NSMouseInRect(mouse, $0.frame, false) })
                ?? NSScreen.main else { return }
        let visible = screen.visibleFrame
        let count = Support.columnCount(sectionCount: sections.count,
                                        availableWidth: Double(min(visible.width * 0.92, 1200)))
        let columns = Support.columns(sections, count: count)
        let size = Support.panelSize(columns: columns, maximumHeight: Double(visible.height * 0.86))
        let width = CGFloat(size.width)
        let height = CGFloat(size.height)
        let frame = NSRect(x: visible.midX - width / 2, y: visible.midY - height / 2,
                           width: width, height: height).integral

        let view = CheatsheetView(appName: app.localizedName ?? "",
                                  icon: app.icon,
                                  columns: columns,
                                  emptyText: emptyText)
        let hosting = NSHostingView(rootView: view)
        hosting.frame = NSRect(origin: .zero, size: frame.size)

        let panel = self.panel ?? CheatsheetPanel(contentRect: frame,
                                                   styleMask: [.borderless, .nonactivatingPanel],
                                                   backing: .buffered, defer: false)
        panel.level = .statusBar
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient, .ignoresCycle]
        panel.setFrame(frame, display: false)
        panel.contentView = hosting
        let isNew = self.panel == nil
        self.panel = panel
        if isNew {
            panel.alphaValue = 0
            panel.orderFrontRegardless()
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.12
                panel.animator().alphaValue = 1
            }
        } else {
            panel.orderFrontRegardless()
        }
        if isPinned { watchWhilePinned() }
    }

    private func watchWhilePinned() {
        guard pinnedMonitors.isEmpty else { return }
        if let monitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown, handler: { [weak self] event in
            if event.keyCode == UInt16(kVK_Escape) { self?.close() }
        }) {
            pinnedMonitors.append(monitor)
        }
        if let monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown, handler: { [weak self] event in
            guard event.keyCode == UInt16(kVK_Escape) else { return event }
            self?.close()
            return nil
        }) {
            pinnedMonitors.append(monitor)
        }
        let clicks: NSEvent.EventTypeMask = [.leftMouseDown, .rightMouseDown, .otherMouseDown]
        if let monitor = NSEvent.addGlobalMonitorForEvents(matching: clicks, handler: { [weak self] _ in
            self?.closeIfOutside()
        }) {
            pinnedMonitors.append(monitor)
        }
        if let monitor = NSEvent.addLocalMonitorForEvents(matching: clicks, handler: { [weak self] event in
            self?.closeIfOutside()
            return event
        }) {
            pinnedMonitors.append(monitor)
        }
        activationObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main
        ) { [weak self] note in
            // Another app coming forward ends the sheet; the target app or this
            // one settling in front after the menu bar panel closes does not.
            guard let self,
                  let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
                  app.processIdentifier != self.targetPID,
                  app.processIdentifier != ProcessInfo.processInfo.processIdentifier else { return }
            self.close()
        }
    }

    private func closeIfOutside() {
        guard let panel else { return }
        if !NSMouseInRect(NSEvent.mouseLocation, panel.frame, false) { close() }
    }

    func close() {
        loadToken += 1
        pendingShow?.cancel()
        pendingShow = nil
        isPinned = false
        showingByHold = false
        removeMonitors(&holdMonitors)
        removeMonitors(&pinnedMonitors)
        if let activationObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(activationObserver)
        }
        activationObserver = nil
        guard let panel else { return }
        self.panel = nil
        panel.orderOut(nil)
        panel.contentView = nil
        panel.close()
    }

    private func removeMonitors(_ monitors: inout [Any]) {
        monitors.forEach(NSEvent.removeMonitor)
        monitors.removeAll()
    }

    /// The app in front, or, when this app is in front because the menu bar
    /// panel was just used, the app owning the frontmost ordinary window.
    private static func targetApplication() -> NSRunningApplication? {
        let ownPID = ProcessInfo.processInfo.processIdentifier
        if let front = NSWorkspace.shared.frontmostApplication, front.processIdentifier != ownPID {
            return front
        }
        let options: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
        guard let list = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]] else {
            return nil
        }
        for info in list {
            guard (info[kCGWindowLayer as String] as? Int) == 0,
                  let pid = info[kCGWindowOwnerPID as String] as? Int32, pid != ownPID,
                  let app = NSRunningApplication(processIdentifier: pid),
                  app.activationPolicy == .regular else { continue }
            return app
        }
        return nil
    }
}

private final class CheatsheetPanel: OverlayPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

private struct CheatsheetView: View {
    let appName: String
    let icon: NSImage?
    let columns: [[ShortcutCheatsheetSupport.Section]]
    let emptyText: String

    private typealias Support = ShortcutCheatsheetSupport

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
                .frame(height: CGFloat(Support.headerHeight), alignment: .top)
            if columns.isEmpty {
                Text(emptyText)
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView(.vertical, showsIndicators: false) {
                    HStack(alignment: .top, spacing: CGFloat(Support.columnSpacing)) {
                        ForEach(Array(columns.enumerated()), id: \.offset) { _, column in
                            VStack(alignment: .leading, spacing: 0) {
                                ForEach(Array(column.enumerated()), id: \.offset) { _, section in
                                    sectionView(section)
                                }
                            }
                            .frame(width: CGFloat(Support.columnWidth), alignment: .topLeading)
                        }
                    }
                }
            }
        }
        .padding(CGFloat(Support.padding))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.10), lineWidth: 1)
        )
    }

    private var header: some View {
        HStack(spacing: 10) {
            if let icon {
                Image(nsImage: icon)
                    .resizable()
                    .frame(width: 26, height: 26)
            }
            Text(appName)
                .font(.system(size: 16, weight: .semibold))
                .lineLimit(1)
            Spacer(minLength: 12)
            Image(systemName: "command")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Brand.accent)
                .frame(width: 26, height: 26)
                .background(Brand.accent.opacity(0.14),
                            in: RoundedRectangle(cornerRadius: 7, style: .continuous))
        }
    }

    private func sectionView(_ section: ShortcutCheatsheetSupport.Section) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(section.title)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(Brand.accent)
                .lineLimit(1)
                .frame(height: CGFloat(Support.sectionHeaderHeight), alignment: .bottomLeading)
            ForEach(Array(section.rows.enumerated()), id: \.offset) { _, row in
                HStack(spacing: 8) {
                    Text(row.title)
                        .font(.system(size: 12.5))
                        .lineLimit(1)
                        .truncationMode(.tail)
                    Spacer(minLength: 6)
                    Text(row.keys)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)
                        .fixedSize()
                }
                .frame(height: CGFloat(Support.rowHeight))
            }
            Color.clear.frame(height: CGFloat(Support.sectionSpacing))
        }
    }
}
