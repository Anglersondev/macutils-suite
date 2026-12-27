// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import Carbon.HIToolbox
import SwiftUI

/// The window grid: one full-screen sheet with every open window in equal
/// tiles, grouped by app, the tidy view Mission Control does not offer. It is
/// built when opened and thrown away when closed, so nothing about it stays
/// in memory between uses.
final class WindowOverviewService: ObservableObject {
    static let shared = WindowOverviewService()
    private(set) static var isLoaded = false

    @Published private(set) var shortcutRegistrationFailed = false

    private let hotkey = QuickToolHotkey(id: 90)
    private var panel: OverviewPanel?
    private var model: WindowOverviewModel?
    private var keyMonitor: Any?
    private var escapeMonitor: Any?
    private var previousApp: NSRunningApplication?

    private init() {
        Self.isLoaded = true
        hotkey.onPress = { [weak self] in self?.toggle() }
    }

    /// Runs on install, uninstall and launch. An uninstall of a service that
    /// never came to life has nothing to tear down, so it stays unbuilt.
    static func syncWithPreferences() {
        guard AppFeature.windowOverview.isAvailable || isLoaded else { return }
        shared.sync()
    }

    private func sync() {
        let available = AppFeature.windowOverview.isAvailable
        let role = GlobalShortcutRole.windowOverview
        let enabled = available
            && UserDefaults.standard.bool(forKey: DefaultsKey.windowOverviewShortcutEnabled)
        shortcutRegistrationFailed = !hotkey.sync(enabled: enabled, shortcut: role.savedShortcut,
                                                  storageKey: role.storageKey)
        if !available { close() }
    }

    var isVisible: Bool { panel != nil }

    func toggle() {
        isVisible ? close(returningFocus: true) : show()
    }

    func show() {
        guard AppFeature.windowOverview.isAvailable, panel == nil else { return }
        let strings = WindowOverviewStrings.localized(L10n.shared.language)
        guard Permissions.shared.accessibility else {
            QuickToolHUD.show(icon: "square.grid.3x3", message: strings.needsAccessibility)
            return
        }
        let mouse = NSEvent.mouseLocation
        guard let screen = NSScreen.screens.first(where: { NSMouseInRect(mouse, $0.frame, false) })
                ?? NSScreen.main else { return }

        let defaults = UserDefaults.standard
        let model = WindowOverviewModel(
            groupsByApp: defaults.bool(forKey: DefaultsKey.windowOverviewGroupByApp),
            displayBounds: defaults.bool(forKey: DefaultsKey.windowOverviewAllDisplays)
                ? nil : CGDisplayBounds(screen.displayID))
        model.onActivate = { [weak self] item in self?.activate(item) }
        model.onClose = { [weak self] in self?.close(returningFocus: true) }

        let panel = OverviewPanel(contentRect: screen.frame,
                                  styleMask: [.borderless, .nonactivatingPanel],
                                  backing: .buffered, defer: false)
        panel.level = .screenSaver
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.isReleasedWhenClosed = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        let host = NSHostingView(rootView: WindowOverviewView(model: model))
        host.frame = NSRect(origin: .zero, size: screen.frame.size)
        host.autoresizingMask = [.width, .height]
        panel.contentView = host
        panel.setFrame(screen.frame, display: false)

        self.model = model
        self.panel = panel
        previousApp = NSWorkspace.shared.frontmostApplication
        installKeyMonitors()
        // The keys belong to the grid while it is up.
        NSApp.activate(ignoringOtherApps: true)
        panel.alphaValue = 0
        panel.makeKeyAndOrderFront(nil)
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.15
            panel.animator().alphaValue = 1
        }
        model.load()
    }

    func close(returningFocus: Bool = false) {
        removeKeyMonitors()
        model?.cancel()
        model = nil
        if let panel {
            panel.orderOut(nil)
            panel.contentView = nil
        }
        panel = nil
        if returningFocus { ScreenRegionPicker.returnFocus(to: previousApp) }
        previousApp = nil
    }

    private func activate(_ item: SwitcherItem) {
        close()
        WindowActivator.activate(item)
    }

    private func installKeyMonitors() {
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self, let model = self.model, event.window === self.panel else { return event }
            switch Int(event.keyCode) {
            case kVK_Escape:
                self.close(returningFocus: true)
            case kVK_Return, kVK_ANSI_KeypadEnter, kVK_Space:
                model.activateSelection()
            case kVK_LeftArrow: model.moveSelection(dx: -1, dy: 0)
            case kVK_RightArrow: model.moveSelection(dx: 1, dy: 0)
            case kVK_UpArrow: model.moveSelection(dx: 0, dy: -1)
            case kVK_DownArrow: model.moveSelection(dx: 0, dy: 1)
            default:
                return event
            }
            return nil
        }
        escapeMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard event.keyCode == UInt16(kVK_Escape) else { return }
            self?.close(returningFocus: true)
        }
    }

    private func removeKeyMonitors() {
        if let keyMonitor { NSEvent.removeMonitor(keyMonitor) }
        if let escapeMonitor { NSEvent.removeMonitor(escapeMonitor) }
        keyMonitor = nil
        escapeMonitor = nil
    }
}

private final class OverviewPanel: OverlayPanel {
    override var canBecomeKey: Bool { true }
}

// MARK: - Model

final class WindowOverviewModel: ObservableObject {
    struct Tile: Identifiable {
        let index: Int
        let item: SwitcherItem
        var id: String { item.id }
    }

    struct Group: Identifiable {
        let id: pid_t
        let name: String
        let icon: NSImage?
        let tiles: [Tile]
    }

    @Published private(set) var groups: [Group] = []
    @Published private(set) var previews: [CGWindowID: CGImage] = [:]
    @Published private(set) var loading = true
    @Published var selection = 0
    var columns = 1

    let groupsByApp: Bool
    private let displayBounds: CGRect?
    var onActivate: ((SwitcherItem) -> Void)?
    var onClose: (() -> Void)?
    private var previewTask: Task<Void, Never>?
    private var generation = 0

    init(groupsByApp: Bool, displayBounds: CGRect?) {
        self.groupsByApp = groupsByApp
        self.displayBounds = displayBounds
    }

    var tiles: [Tile] { groups.flatMap(\.tiles) }

    func load() {
        generation += 1
        let generation = generation
        let snapshot = WindowEnumerator.snapshot()
        let own = getpid()
        let bounds = displayBounds
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let windows = WindowEnumerator.listWindowsForOrganizer(snapshot: snapshot).filter { window in
                window.isOnScreen && !window.isAppHidden && !window.isMinimized && window.windowID != nil
                    && window.windowOwnerPID != own && window.frame.width > 60 && window.frame.height > 60
                    && (bounds.map { $0.intersects(window.frame) } ?? true)
            }
            DispatchQueue.main.async {
                guard let self, self.generation == generation else { return }
                self.build(from: windows)
            }
        }
    }

    func cancel() {
        generation += 1
        previewTask?.cancel()
        previewTask = nil
    }

    /// Apps keep the order the window list gives them, the most recently
    /// used first, and so do the windows inside each app.
    private func build(from windows: [SwitcherItem]) {
        var seen = Set<CGWindowID>()
        var order: [pid_t] = []
        var byApp: [pid_t: [SwitcherItem]] = [:]
        for item in windows {
            guard let id = item.windowID, seen.insert(id).inserted else { continue }
            if byApp[item.pid] == nil { order.append(item.pid) }
            byApp[item.pid, default: []].append(item)
        }
        var index = 0
        var built: [Group] = []
        if groupsByApp {
            for pid in order {
                let items = byApp[pid] ?? []
                let tiles = items.map { item -> Tile in
                    defer { index += 1 }
                    return Tile(index: index, item: item)
                }
                built.append(Group(id: pid, name: items.first?.appName ?? "",
                                   icon: NSRunningApplication(processIdentifier: pid)?.icon,
                                   tiles: tiles))
            }
        } else {
            let all = order.flatMap { byApp[$0] ?? [] }
            let tiles = all.enumerated().map { Tile(index: $0.offset, item: $0.element) }
            built = [Group(id: 0, name: "", icon: nil, tiles: tiles)]
        }
        groups = built
        selection = 0
        loading = false
        let items = tiles.map(\.item)
        guard !items.isEmpty else { return }
        previewTask = WindowPreviewProvider.shared.refreshPreviews(
            for: items, maxPixelSize: 520, excludedAppsKey: DefaultsKey.switcherPreviewExcludedApps
        ) { [weak self] id, image in
            self?.previews[id] = image
        }
    }

    func icon(for pid: pid_t) -> NSImage? {
        groups.first { $0.id == pid }?.icon ?? NSRunningApplication(processIdentifier: pid)?.icon
    }

    func moveSelection(dx: Int, dy: Int) {
        selection = WindowOverviewLayout.move(from: selection, groupSizes: groups.map(\.tiles.count),
                                              columns: columns, dx: dx, dy: dy)
    }

    func activateSelection() {
        let all = tiles
        guard all.indices.contains(selection) else { return }
        onActivate?(all[selection].item)
    }

    func activate(_ tile: Tile) {
        onActivate?(tile.item)
    }

    func close() { onClose?() }
}

// MARK: - View

private struct WindowOverviewView: View {
    @ObservedObject var model: WindowOverviewModel
    @ObservedObject private var l10n = L10n.shared

    var body: some View {
        let strings = WindowOverviewStrings.localized(l10n.language)
        ZStack {
            Rectangle()
                .fill(.ultraThinMaterial)
                .overlay(Color.black.opacity(0.28))
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture { model.close() }

            GeometryReader { geometry in
                let area = CGSize(width: max(200, geometry.size.width - 120),
                                  height: max(200, geometry.size.height - 150))
                content(strings: strings, area: area)
                    .frame(width: area.width, height: area.height)
                    .position(x: geometry.size.width / 2, y: geometry.size.height / 2 - 10)
            }

            VStack {
                Spacer()
                Text(strings.hint)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(.black.opacity(0.35), in: Capsule())
                    .padding(.bottom, 28)
            }
            .allowsHitTesting(false)
        }
    }

    @ViewBuilder
    private func content(strings: WindowOverviewStrings, area: CGSize) -> some View {
        if model.loading {
            ProgressView()
                .controlSize(.large)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if model.groups.allSatisfy({ $0.tiles.isEmpty }) {
            Text(strings.empty)
                .font(.title3.weight(.medium))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            let sizes = model.groups.map(\.tiles.count)
            let tileWidth = WindowOverviewLayout.tileWidth(groupSizes: sizes, in: area,
                                                           showsHeaders: model.groupsByApp)
            let columns = WindowOverviewLayout.columns(tileWidth: tileWidth, availableWidth: area.width)
            let fits = WindowOverviewLayout.height(groupSizes: sizes, tileWidth: tileWidth,
                                                   availableWidth: area.width,
                                                   showsHeaders: model.groupsByApp) <= area.height
            ScrollView(.vertical, showsIndicators: !fits) {
                VStack(alignment: .leading, spacing: WindowOverviewLayout.spacing) {
                    ForEach(model.groups) { group in
                        groupView(group, tileWidth: tileWidth, columns: columns)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(minHeight: fits ? area.height : 0, alignment: .center)
            }
            .scrollDisabled(fits)
            .onAppear { model.columns = columns }
            .onChange(of: columns) { _, value in model.columns = value }
        }
    }

    private func groupView(_ group: WindowOverviewModel.Group, tileWidth: CGFloat, columns: Int) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if model.groupsByApp {
                HStack(spacing: 8) {
                    appIcon(group.icon).frame(width: 22, height: 22)
                    Text(group.name)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                    Text("\(group.tiles.count)")
                        .font(.system(size: 11, weight: .semibold).monospacedDigit())
                        .foregroundStyle(.white.opacity(0.75))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 1)
                        .background(.white.opacity(0.16), in: Capsule())
                }
                .frame(height: WindowOverviewLayout.headerHeight - 8)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.fixed(tileWidth),
                                                         spacing: WindowOverviewLayout.spacing),
                                     count: columns),
                      alignment: .leading,
                      spacing: WindowOverviewLayout.spacing) {
                ForEach(group.tiles) { tile in
                    tileView(tile, width: tileWidth)
                }
            }
        }
    }

    private func tileView(_ tile: WindowOverviewModel.Tile, width: CGFloat) -> some View {
        let selected = model.selection == tile.index
        let height = width * WindowOverviewLayout.tileAspect
        return VStack(spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.black.opacity(0.3))
                if let id = tile.item.windowID, let image = model.previews[id] {
                    Image(decorative: image, scale: 1)
                        .resizable()
                        .interpolation(.medium)
                        .scaledToFit()
                        .padding(8)
                } else {
                    appIcon(model.icon(for: tile.item.pid))
                        .frame(width: min(64, height * 0.45), height: min(64, height * 0.45))
                }
            }
            .frame(width: width, height: height)
            .overlay {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(selected ? Brand.accent : Color.white.opacity(0.14),
                                  lineWidth: selected ? 3 : 1)
            }
            .shadow(color: .black.opacity(selected ? 0.35 : 0.15), radius: selected ? 10 : 4, y: 2)
            .scaleEffect(selected ? 1.02 : 1)
            HStack(spacing: 5) {
                if !model.groupsByApp {
                    appIcon(model.icon(for: tile.item.pid)).frame(width: 14, height: 14)
                }
                Text(tile.item.displayTitle)
                    .font(.system(size: 12, weight: selected ? .semibold : .medium))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            .frame(width: width, height: WindowOverviewLayout.labelHeight - 6)
        }
        .contentShape(Rectangle())
        .onHover { inside in
            if inside { model.selection = tile.index }
        }
        .onTapGesture { model.activate(tile) }
        .animation(.easeOut(duration: 0.12), value: selected)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(tile.item.accessibilityTitle)
        .accessibilityAddTraits(.isButton)
    }

    private func appIcon(_ icon: NSImage?) -> some View {
        Group {
            if let icon {
                Image(nsImage: icon).resizable().scaledToFit()
            } else {
                Image(systemName: "macwindow").resizable().scaledToFit().foregroundStyle(.white.opacity(0.7))
            }
        }
        .accessibilityHidden(true)
    }
}
