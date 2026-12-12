// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import SwiftUI

struct WindowOrganizerStrings {
    let title: String
    let hint: String
    let empty: String
    let refresh: String
    let display: String
    let windowList: String

    static func localized(_ language: AppLanguage) -> Self {
        switch language {
        case .ptBR: return .init(title: "Organizar janelas visualmente", hint: "Arraste a miniatura para mover. Puxe o canto azul para redimensionar.", empty: "Nenhuma janela disponível nesta tela.", refresh: "Atualizar janelas", display: "Tela", windowList: "Janelas")
        case .es: return .init(title: "Organizar ventanas visualmente", hint: "Arrastra la miniatura para moverla. Tira de la esquina azul para cambiar el tamaño.", empty: "No hay ventanas disponibles en esta pantalla.", refresh: "Actualizar ventanas", display: "Pantalla", windowList: "Ventanas")
        default: return .init(title: "Visual Window Organizer", hint: "Drag a window to move it. Drag its blue corner to resize it.", empty: "No windows available on this display.", refresh: "Refresh windows", display: "Display", windowList: "Windows")
        }
    }
}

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
        let size = CGSize(width: min(970, visible.width - 48), height: min(670, visible.height - 48))
        let rect = CGRect(x: visible.midX - size.width / 2, y: visible.midY - size.height / 2,
                          width: size.width, height: size.height)
        let window = NSWindow(contentRect: rect, styleMask: [.titled, .closable, .resizable],
                              backing: .buffered, defer: false)
        let host = NSHostingController(rootView: WindowOrganizerView(displayID: screen?.displayID) { [weak self] in
            self?.window?.close()
        })
        host.sizingOptions = []
        window.contentViewController = host
        window.setFrame(rect, display: false)
        window.title = WindowOrganizerStrings.localized(L10n.shared.language).title
        window.contentMinSize = CGSize(width: 560, height: 340)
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

    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var permissions = Permissions.shared
    @State private var displayID: CGDirectDisplayID?
    @State private var screens: [NSScreen] = []
    @State private var windowsByDisplay: [CGDirectDisplayID: [SwitcherItem]] = [:]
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
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                if permissions.accessibility {
                    Text(strings.hint).font(.callout).foregroundStyle(.secondary)
                }
                Spacer()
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
                Button(SystemCaptureStrings.localized(l10n.language).close, action: close)
                    .keyboardShortcut(.cancelAction)
            }
            if let error {
                Label(message(for: error), systemImage: "exclamationmark.triangle")
                    .font(.callout).foregroundStyle(.orange)
            }
            if !permissions.accessibility {
                PermissionRow(kind: .accessibility)
                Spacer()
            } else if let screen = activeScreen {
                let area = WindowLayoutService.shared.organizerBounds(on: screen)
                HStack(spacing: 14) {
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 3) {
                            Text(strings.windowList)
                                .font(.headline)
                                .padding(.horizontal, 6)
                                .padding(.bottom, 4)
                                .accessibilityAddTraits(.isHeader)
                            ForEach(entries) { item in
                                Button { selected = item.id } label: {
                                    HStack {
                                        appIcon(item).frame(width: 20, height: 20)
                                        Text(item.displayTitle).lineLimit(2).multilineTextAlignment(.leading)
                                        Spacer(minLength: 0)
                                    }
                                    .padding(6)
                                    .contentShape(Rectangle())
                                    .background(selected == item.id ? Color.accentColor.opacity(0.17) : .clear,
                                                in: RoundedRectangle(cornerRadius: 6))
                                }
                                .buttonStyle(.plain)
                                .accessibilityAddTraits(selected == item.id ? .isSelected : [])
                                .help(item.accessibilityTitle)
                            }
                        }
                    }
                    .frame(width: 176)
                    Divider()
                    GeometryReader { geometry in
                        let scale = min(geometry.size.width / area.width, geometry.size.height / area.height)
                        let width = area.width * scale
                        let height = area.height * scale
                        ZStack(alignment: .topLeading) {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(nsColor: .underPageBackgroundColor))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 12)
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
                        .frame(width: width, height: height)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(nsColor: .windowBackgroundColor))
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
                    .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 5))
                    .padding(3)
            }
        }
        .frame(width: rect.width * scale, height: rect.height * scale)
        .clipShape(RoundedRectangle(cornerRadius: 6))
        .overlay {
            RoundedRectangle(cornerRadius: 6)
                .strokeBorder(active ? Color.accentColor : Color.secondary.opacity(0.3), lineWidth: active ? 2 : 1)
                .allowsHitTesting(false)
        }
        .overlay {
            OrganizerPointerSurface(selected: active, onPress: { resizing in
                settleTask?.cancel()
                selected = item.id
                error = nil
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
                        if let windowID = item.windowID {
                            settleTask = Task { @MainActor in
                                try? await Task.sleep(for: .milliseconds(220))
                                guard !Task.isCancelled, let actual = WindowServerSupport.frame(ofWindowID: windowID)
                                else { return }
                                draftFrames[item.id] = actual
                            }
                        }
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

    private func refresh() {
        settleTask?.cancel()
        queryTask?.cancel()
        previewTask?.cancel()
        drag = nil
        error = nil
        previews = [:]
        windowsByDisplay = [:]
        icons = [:]
        guard permissions.accessibility else { loading = false; return }
        screens = NSScreen.screens
        if activeScreen == nil { displayID = screens.first?.displayID }
        loading = true
        let snapshot = WindowEnumerator.snapshot()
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
            for item in windows {
                guard let id = item.windowID, seen.insert(id).inserted,
                      let index = WindowLayoutGeometry.organizerDisplay(for: item.frame, in: displays) else { continue }
                grouped[screens[index].displayID, default: []].append(item)
            }
            windowsByDisplay = grouped
            for pid in Set(grouped.values.flatMap { $0.map(\.pid) }) {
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
