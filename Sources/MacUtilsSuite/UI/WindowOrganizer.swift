// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import SwiftUI

final class WindowOrganizerController: NSObject, NSWindowDelegate {
    static let shared = WindowOrganizerController()
    private var window: NSWindow?

    func open() {
        guard AppFeature.windowLayout.isAvailable else { return }
        if let window {
            NSApp.activate(ignoringOtherApps: true)
            window.makeKeyAndOrderFront(nil)
            return
        }

        let screen = NSScreen.withMouse ?? NSScreen.main
        let visible = screen?.visibleFrame ?? CGRect(x: 0, y: 0, width: 900, height: 680)
        let size = CGSize(width: min(1060, visible.width - 48), height: min(700, visible.height - 48))
        let rect = CGRect(x: visible.midX - size.width / 2, y: visible.midY - size.height / 2,
                          width: size.width, height: size.height)
        let window = NSWindow(contentRect: rect, styleMask: [.titled, .closable, .resizable, .miniaturizable],
                              backing: .buffered, defer: false)
        let host = NSHostingController(rootView: WindowOrganizerView(displayID: screen?.displayID) { [weak self] in
            self?.window?.close()
        })
        host.sizingOptions = []
        window.contentViewController = host
        window.setFrame(rect, display: false)
        window.title = WindowOrganizerStrings.localized(L10n.shared.language).title
        window.contentMinSize = CGSize(width: 680, height: 440)
        window.isReleasedWhenClosed = false
        window.isRestorable = false
        window.delegate = self
        self.window = window
        appDelegate()?.closePopover(animated: false)
        WindowActivationPolicy.retain()
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    func windowWillClose(_ notification: Notification) {
        guard let closing = notification.object as? NSWindow, closing === window else { return }
        window = nil
        // Removing the host ends its thumbnail and inventory tasks immediately.
        closing.contentViewController = nil
        WindowActivationPolicy.release()
    }
}

private struct WindowOrganizerView: View {
    private struct Drag {
        let id: String
        let original: CGRect
        let resizing: Bool
        var rect: CGRect
    }

    /// One window to place: where, and on which display that place lies.
    private struct Move {
        let item: SwitcherItem
        let frame: CGRect
        let displayID: CGDirectDisplayID
    }

    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var permissions = Permissions.shared
    @State private var displayID: CGDirectDisplayID?
    @State private var screens: [NSScreen] = []
    /// Every window the organizer can move, front to back, on all displays.
    @State private var allWindows: [SwitcherItem] = []
    @State private var windowsByDisplay: [CGDirectDisplayID: [SwitcherItem]] = [:]
    @State private var bundleIDs: [pid_t: String] = [:]
    @State private var icons: [pid_t: NSImage] = [:]
    @State private var previews: [CGWindowID: CGImage] = [:]
    @State private var draftFrames: [String: CGRect] = [:]
    @State private var selected: String?
    @State private var drag: Drag?
    @State private var loading = true
    @State private var queryTask: Task<Void, Never>?
    @State private var settleTask: Task<Void, Never>?
    @State private var previewTask: Task<Void, Never>?
    @State private var error: WindowLayoutError?
    @State private var status: String?
    /// The places the last Arrange all or layout moved windows from.
    @State private var undoMoves: [Move] = []
    @State private var layouts = WindowOrganizerLayouts.load()
    /// The name being typed for a new layout; nil while no layout is being saved.
    @State private var namingLayout: String?
    let close: () -> Void

    init(displayID: CGDirectDisplayID?, close: @escaping () -> Void) {
        _displayID = State(initialValue: displayID)
        self.close = close
    }

    private var strings: WindowOrganizerStrings { .localized(l10n.language) }
    private var layout: WindowLayoutFeatureStrings { FeatureStrings.windowLayout(l10n.language) }

    private var activeScreen: NSScreen? { screens.first { $0.displayID == displayID } }

    private var entries: [SwitcherItem] { displayID.flatMap { windowsByDisplay[$0] } ?? [] }

    var body: some View {
        VStack(spacing: 0) {
            toolbar
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            Divider()
            if !permissions.accessibility {
                VStack(alignment: .leading) {
                    PermissionRow(kind: .accessibility)
                    Spacer()
                }
                .padding(16)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            } else {
                HStack(spacing: 0) {
                    sidebar
                        .frame(width: 228)
                    Divider()
                    VStack(alignment: .leading, spacing: 10) {
                        if let error {
                            Label(message(for: error), systemImage: "exclamationmark.triangle.fill")
                                .font(.callout)
                                .foregroundStyle(.orange)
                        } else if let status {
                            Label(status, systemImage: "checkmark.circle.fill")
                                .font(.callout)
                                .foregroundStyle(Brand.accent)
                        }
                        if let screen = activeScreen {
                            canvas(area: WindowLayoutService.shared.organizerBounds(on: screen))
                        } else {
                            Spacer()
                        }
                        Text(strings.hint)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }
                    .padding(16)
                }
            }
            Divider()
            footer
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(nsColor: .windowBackgroundColor))
        .tint(Brand.accent)
        .onAppear(perform: refresh)
        .onDisappear {
            settleTask?.cancel()
            queryTask?.cancel()
            previewTask?.cancel()
        }
        .onChange(of: displayID) { _, _ in
            drag = nil
            updatePreviews()
        }
        .onChange(of: permissions.screenRecording) { _, _ in updatePreviews() }
        .onChange(of: permissions.accessibility) { _, _ in refresh() }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didChangeScreenParametersNotification)) { _ in
            refresh()
        }
    }

    // MARK: - Bars

    private var toolbar: some View {
        HStack(spacing: 8) {
            Text(strings.arrange)
                .font(.headline)
                .padding(.trailing, 4)
            ForEach(WindowOrganizerArrangement.allCases) { arrangement in
                Button {
                    arrange(arrangement)
                } label: {
                    Label(arrangementTitle(arrangement), systemImage: arrangement.systemImage)
                }
                .help(arrangementHelp(arrangement))
            }
            .disabled(entries.isEmpty || !permissions.accessibility)
            if !undoMoves.isEmpty {
                Button(action: undo) {
                    Label(strings.undo, systemImage: "arrow.uturn.backward")
                }
            }
            Spacer(minLength: 12)
            if screens.count > 1 {
                Picker(strings.display, selection: $displayID) {
                    ForEach(screens, id: \.displayID) { screen in
                        Text(screen.localizedName).tag(Optional(screen.displayID))
                    }
                }
                .fixedSize()
            }
            Button(action: refresh) { Image(systemName: "arrow.clockwise") }
                .help(strings.refresh)
                .accessibilityLabel(strings.refresh)
        }
        .controlSize(.large)
    }

    private var footer: some View {
        HStack(alignment: .center, spacing: 10) {
            Image(systemName: "info.circle")
                .foregroundStyle(.secondary)
            Text(strings.missionControlNote)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 12)
            Button(SystemCaptureStrings.localized(l10n.language).close, action: close)
                .keyboardShortcut(.cancelAction)
                .controlSize(.large)
        }
    }

    // MARK: - Sidebar

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 2) {
                    Text(strings.windowList)
                        .font(.headline)
                        .padding(.horizontal, 8)
                        .padding(.bottom, 6)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(entries) { item in
                        Button { selected = item.id } label: {
                            HStack(spacing: 8) {
                                appIcon(item).frame(width: 20, height: 20)
                                Text(item.displayTitle)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)
                                Spacer(minLength: 0)
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 6)
                            .contentShape(Rectangle())
                            .background(selected == item.id ? Brand.accent.opacity(0.16) : .clear,
                                        in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(selected == item.id ? .isSelected : [])
                        .help(item.accessibilityTitle)
                    }
                }
                .padding(10)
            }
            Divider()
            layoutsSection
                .padding(12)
        }
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.5))
    }

    private var layoutsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(strings.layouts)
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            if layouts.isEmpty, namingLayout == nil {
                Text(strings.layoutsEmpty)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ForEach(layouts) { saved in
                HStack(spacing: 6) {
                    Image(systemName: "rectangle.3.group")
                        .foregroundStyle(Brand.accent)
                        .accessibilityHidden(true)
                    Text(saved.name)
                        .lineLimit(1)
                        .truncationMode(.tail)
                    Spacer(minLength: 4)
                    Button(strings.apply) { apply(saved) }
                        .controlSize(.small)
                    Button {
                        delete(saved)
                    } label: {
                        Image(systemName: "trash")
                    }
                    .buttonStyle(.borderless)
                    .help(strings.delete)
                    .accessibilityLabel("\(strings.delete), \(saved.name)")
                }
            }
            if namingLayout != nil {
                HStack(spacing: 6) {
                    TextField(strings.layoutName, text: Binding(get: { namingLayout ?? "" },
                                                                set: { namingLayout = $0 }))
                        .textFieldStyle(.roundedBorder)
                        .onSubmit(saveLayout)
                        .onExitCommand { namingLayout = nil }
                    Button(strings.save, action: saveLayout)
                }
            } else {
                Button {
                    namingLayout = WindowOrganizerLayouts.nextDefaultName(format: strings.layoutDefaultName,
                                                                          existing: layouts)
                } label: {
                    Label(strings.saveLayout, systemImage: "plus")
                }
                .disabled(allWindows.isEmpty || layouts.count >= WindowOrganizerLayouts.maximumCount)
            }
        }
    }

    // MARK: - Map of the display

    private func canvas(area: CGRect) -> some View {
        GeometryReader { geometry in
            let scale = min(geometry.size.width / area.width, geometry.size.height / area.height)
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color(nsColor: .underPageBackgroundColor))
                    .overlay {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(.quaternary)
                    }
                if entries.isEmpty {
                    Group {
                        if loading { ProgressView() }
                        else { Text(strings.empty).foregroundStyle(.secondary) }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                ForEach(Array(entries.reversed())) { item in
                    miniature(item, area: area, scale: scale)
                        .zIndex(item.id == selected ? 1 : 0)
                }
            }
            .frame(width: area.width * scale, height: area.height * scale)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func miniature(_ item: SwitcherItem, area: CGRect, scale: CGFloat) -> some View {
        let original = draftFrames[item.id] ?? item.frame
        let rect = drag?.id == item.id ? drag?.rect ?? original : original
        let active = selected == item.id
        return ZStack(alignment: .bottomTrailing) {
            VStack(spacing: 0) {
                HStack(spacing: 5) {
                    appIcon(item).frame(width: 14, height: 14)
                    Text(item.displayTitle).lineLimit(1)
                        .font(.caption.weight(.medium))
                    Spacer(minLength: 0)
                }
                .padding(5)
                .background(Color(nsColor: .windowBackgroundColor))
                Rectangle().fill(Color(nsColor: .controlBackgroundColor))
                    .overlay {
                        if let id = item.windowID, let image = previews[id] {
                            Image(decorative: image, scale: 1)
                                .resizable()
                                .scaledToFit()
                        } else {
                            appIcon(item).frame(width: 32, height: 32).opacity(0.5)
                        }
                    }
                    .clipped()
            }
            if active {
                Image(systemName: "arrow.up.left.and.arrow.down.right")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 23, height: 23)
                    .background(Brand.accent, in: RoundedRectangle(cornerRadius: 5, style: .continuous))
                    .padding(3)
            }
        }
        .frame(width: rect.width * scale, height: rect.height * scale)
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .strokeBorder(active ? Brand.accent : Color.secondary.opacity(0.3), lineWidth: active ? 2 : 1)
                .allowsHitTesting(false)
        }
        .overlay {
            OrganizerPointerSurface(selected: active, onPress: { resizing in
                settleTask?.cancel()
                selected = item.id
                error = nil
                status = nil
                drag = Drag(id: item.id, original: original, resizing: resizing, rect: original)
            }, onDrag: { translation, released in
                guard var current = drag, current.id == item.id else { return }
                current.rect = WindowLayoutGeometry.organizerFrame(from: current.original, translation: translation,
                                                                   scale: scale, area: area, resizing: current.resizing)
                if released {
                    drag = nil
                    guard translation != .zero, current.rect != current.original, let displayID else { return }
                    let result = WindowLayoutService.shared.organize(item, in: current.rect.integral,
                                                                     on: displayID, resizing: current.resizing)
                    switch result {
                    case .success:
                        // The compositor can still report the old frame on mouse-up.
                        // Keep the handle under the pointer, then read the size the app accepted.
                        draftFrames[item.id] = current.rect.integral
                        settle([item])
                    case .failure(let failure):
                        error = failure
                    }
                } else {
                    drag = current
                }
            })
        }
        .offset(x: (rect.minX - area.minX) * scale, y: (rect.minY - area.minY) * scale)
        .accessibilityLabel(item.accessibilityTitle)
    }

    private func appIcon(_ item: SwitcherItem) -> some View {
        let icon = icons[item.pid]
        return Group {
            if let icon { Image(nsImage: icon).resizable().scaledToFit() }
            else { Image(systemName: "macwindow").resizable().scaledToFit() }
        }
        .accessibilityHidden(true)
    }

    // MARK: - Arrange, layouts, undo

    private func arrangementTitle(_ arrangement: WindowOrganizerArrangement) -> String {
        switch arrangement {
        case .grid: return strings.grid
        case .columns: return strings.columns
        case .cascade: return strings.cascade
        }
    }

    private func arrangementHelp(_ arrangement: WindowOrganizerArrangement) -> String {
        switch arrangement {
        case .grid: return strings.gridHelp
        case .columns: return strings.columnsHelp
        case .cascade: return strings.cascadeHelp
        }
    }

    private func arrange(_ arrangement: WindowOrganizerArrangement) {
        guard let displayID, let screen = activeScreen else { return }
        let area = WindowLayoutService.shared.organizerBounds(on: screen)
        let windows = entries
        let frames = arrangement.frames(count: windows.count, in: area)
        status = nil
        perform(zip(windows, frames).map { Move(item: $0, frame: $1, displayID: displayID) })
        settle(windows)
    }

    private func apply(_ saved: SavedWindowLayout) {
        let candidates = allWindows.map {
            WindowOrganizerCandidate(bundleID: bundleIDs[$0.pid] ?? "", title: $0.title)
        }
        let displays = screens.map { CGDisplayBounds($0.displayID) }
        var moves: [Move] = []
        for pair in WindowOrganizerLayouts.match(saved.windows, to: candidates) {
            let target = saved.windows[pair.saved]
            // A window saved on a display that is gone stays where it is.
            guard let index = WindowLayoutGeometry.organizerDisplay(for: target.frame, in: displays) else { continue }
            moves.append(Move(item: allWindows[pair.candidate], frame: target.frame,
                              displayID: screens[index].displayID))
        }
        let moved = perform(moves)
        status = String(format: strings.layoutApplied,
                        locale: Locale(identifier: l10n.language.rawValue), moved, saved.windows.count)
        refreshSoon()
    }

    private func undo() {
        let moves = undoMoves
        undoMoves = []
        status = nil
        for move in moves {
            WindowLayoutService.shared.organize(move.item, in: move.frame, on: move.displayID, resizing: true)
        }
        refreshSoon()
    }

    /// Places each window in turn and keeps where they were for Undo.
    @discardableResult
    private func perform(_ moves: [Move]) -> Int {
        settleTask?.cancel()
        drag = nil
        error = nil
        let displays = screens.map { CGDisplayBounds($0.displayID) }
        var undo: [Move] = []
        var lastFailure: WindowLayoutError?
        for move in moves {
            let before = draftFrames[move.item.id] ?? move.item.frame
            let target = move.frame.integral
            switch WindowLayoutService.shared.organize(move.item, in: target, on: move.displayID, resizing: true) {
            case .success:
                let home = WindowLayoutGeometry.organizerDisplay(for: before, in: displays)
                    .map { screens[$0].displayID } ?? move.displayID
                undo.append(Move(item: move.item, frame: before, displayID: home))
                draftFrames[move.item.id] = target
            case .failure(let failure):
                lastFailure = failure
            }
        }
        if !undo.isEmpty { undoMoves = undo }
        if undo.isEmpty, let lastFailure { error = lastFailure }
        return undo.count
    }

    private func saveLayout() {
        guard let typed = namingLayout else { return }
        let name = typed.trimmingCharacters(in: .whitespacesAndNewlines)
        let windows = allWindows.compactMap { item -> SavedWindowLayout.Window? in
            guard let bundleID = bundleIDs[item.pid] else { return nil }
            return SavedWindowLayout.Window(bundleID: bundleID, title: item.title,
                                            frame: draftFrames[item.id] ?? item.frame)
        }
        namingLayout = nil
        guard !windows.isEmpty else { return }
        let fallback = WindowOrganizerLayouts.nextDefaultName(format: strings.layoutDefaultName, existing: layouts)
        layouts.append(SavedWindowLayout(id: UUID(), name: name.isEmpty ? fallback : name, windows: windows))
        WindowOrganizerLayouts.store(layouts)
    }

    private func delete(_ saved: SavedWindowLayout) {
        layouts.removeAll { $0.id == saved.id }
        WindowOrganizerLayouts.store(layouts)
    }

    /// Reads back the frames the apps accepted, which can differ from the
    /// ones asked for when a window has a minimum or fixed size.
    private func settle(_ items: [SwitcherItem]) {
        settleTask?.cancel()
        settleTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(250))
            guard !Task.isCancelled else { return }
            for item in items {
                guard let windowID = item.windowID,
                      let actual = WindowServerSupport.frame(ofWindowID: windowID) else { continue }
                draftFrames[item.id] = actual
            }
        }
    }

    /// A layout can move windows between displays, so the lists are read again.
    private func refreshSoon() {
        settleTask?.cancel()
        settleTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(350))
            guard !Task.isCancelled else { return }
            reload()
        }
    }

    // MARK: - Window list

    private func refresh() {
        status = nil
        reload()
    }

    private func reload() {
        settleTask?.cancel()
        queryTask?.cancel()
        previewTask?.cancel()
        drag = nil
        error = nil
        previews = [:]
        windowsByDisplay = [:]
        allWindows = []
        icons = [:]
        guard permissions.accessibility else { loading = false; return }
        screens = NSScreen.screens
        if activeScreen == nil { displayID = screens.first?.displayID }
        loading = true
        let snapshot = WindowEnumerator.snapshot()
        var ids: [pid_t: String] = [:]
        for app in snapshot.runningApps {
            if let bundleID = app.bundleIdentifier { ids[app.pid] = bundleID }
        }
        bundleIDs = ids
        let ignored = WindowLayoutIgnoredApps.shared.apps
        let excludedPIDs = Set(snapshot.runningApps.filter {
            WindowLayoutIgnoredApps.matches(bundleID: $0.bundleIdentifier, executablePath: $0.executablePath, apps: ignored)
        }.map(\.pid))
        let query = Task.detached(priority: .userInitiated) {
            WindowEnumerator.listWindowsForOrganizer(snapshot: snapshot).filter {
                $0.isOnScreen && !$0.isAppHidden && !$0.isMinimized && !$0.isFullscreen
                    && !excludedPIDs.contains($0.pid) && $0.windowID != nil && $0.windowOwnerPID != ProcessInfo.processInfo.processIdentifier
                    && $0.frame.width > 80 && $0.frame.height > 80
            }
        }
        queryTask = Task { @MainActor in
            let windows = await withTaskCancellationHandler { await query.value } onCancel: { query.cancel() }
            guard !Task.isCancelled else { return }
            var seen = Set<CGWindowID>()
            let displays = screens.map { CGDisplayBounds($0.displayID) }
            var grouped: [CGDirectDisplayID: [SwitcherItem]] = [:]
            var all: [SwitcherItem] = []
            for item in windows {
                guard let id = item.windowID, seen.insert(id).inserted,
                      let index = WindowLayoutGeometry.organizerDisplay(for: item.frame, in: displays) else { continue }
                grouped[screens[index].displayID, default: []].append(item)
                all.append(item)
            }
            windowsByDisplay = grouped
            allWindows = all
            for pid in Set(all.map(\.pid)) {
                icons[pid] = NSRunningApplication(processIdentifier: pid)?.icon
            }
            draftFrames = [:]
            loading = false
            updatePreviews()
        }
    }

    private func updatePreviews() {
        previewTask?.cancel()
        previews = [:]
        if !entries.contains(where: { $0.id == selected }) { selected = entries.first?.id }
        guard permissions.accessibility, permissions.screenRecording, !entries.isEmpty else { return }
        previewTask = WindowPreviewProvider.shared.refreshPreviews(
            for: entries, maxPixelSize: 400, excludedAppsKey: DefaultsKey.switcherPreviewExcludedApps
        ) { id, image in
            previews[id] = image
        }
    }

    private func message(for error: WindowLayoutError) -> String {
        switch error {
        case .missingAccessibility: return layout.missingPermission
        case .appAccessDenied(let name):
            let guide = FeatureStrings.permissionGuide(l10n.language)
            let path = Permissions.supportsScopedAccess ? guide.appControlPath : l10n.s.permissionAccessibility
            return "\(name) · \(l10n.s.permissionRequired)\n\(path)"
        case .noWindow: return layout.noWindow
        case .noRestore, .failed: return layout.failed
        }
    }
}

/// One local mouse target keeps ownership of a press as the miniature moves
/// beneath it. Measure in window coordinates so resizing cannot shift the origin.
private struct OrganizerPointerSurface: NSViewRepresentable {
    let selected: Bool
    let onPress: (Bool) -> Void
    let onDrag: (CGSize, Bool) -> Void

    func makeNSView(context: Context) -> PointerView { PointerView() }

    func updateNSView(_ view: PointerView, context: Context) {
        view.input = self
    }

    final class PointerView: NSView {
        var input: OrganizerPointerSurface?
        private var start: CGPoint?
        private var dragged = false

        override var isFlipped: Bool { true }
        override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

        override func mouseDown(with event: NSEvent) {
            let point = convert(event.locationInWindow, from: nil)
            let handle = CGRect(x: bounds.maxX - 29, y: bounds.maxY - 29, width: 29, height: 29)
            start = event.locationInWindow
            dragged = false
            input?.onPress(input?.selected == true && handle.contains(point))
        }

        override func mouseDragged(with event: NSEvent) { update(event, released: false) }
        override func mouseUp(with event: NSEvent) { update(event, released: true) }

        private func update(_ event: NSEvent, released: Bool) {
            guard let start else { return }
            let delta = CGSize(width: event.locationInWindow.x - start.x, height: start.y - event.locationInWindow.y)
            dragged = dragged || hypot(delta.width, delta.height) >= 3
            if dragged || released { input?.onDrag(dragged ? delta : .zero, released) }
            if released { self.start = nil }
        }
    }
}
