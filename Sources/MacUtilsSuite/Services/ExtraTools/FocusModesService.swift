// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit

/// Modes: named setups such as Work, Meeting or Game. Turning one on opens
/// its apps, quits the ones it names, can hide everything else, puts the
/// windows in a saved layout and runs a Shortcuts shortcut (a Focus, say).
/// Turning it off shows the hidden apps again and runs its closing shortcut.
///
/// It only acts when a mode is switched; nothing runs in between.
final class FocusModesService: ObservableObject {
    static let shared = FocusModesService()
    private(set) static var isLoaded = false

    @Published private(set) var profiles: [FocusModeProfile] = []
    @Published private(set) var activeID: UUID?

    private var hiddenApps: [NSRunningApplication] = []
    private var layoutWork: DispatchWorkItem?

    private init() {
        Self.isLoaded = true
        reload()
    }

    static func syncWithPreferences() {
        guard AppFeature.focusModes.isAvailable || isLoaded else { return }
        shared.sync()
    }

    private func sync() {
        if !AppFeature.focusModes.isAvailable {
            // Removing the feature leaves the Mac as it is, apart from the
            // apps this mode hid, which come back.
            restoreHiddenApps()
            setActive(nil)
        }
    }

    var activeProfile: FocusModeProfile? {
        guard let activeID else { return nil }
        return profiles.first { $0.id == activeID }
    }

    private var strings: FocusModesStrings { FocusModesStrings.localized(L10n.shared.language) }

    // MARK: Storage

    func reload() {
        let defaults = UserDefaults.standard
        if let saved = FocusModesStore.load(from: defaults) {
            profiles = saved
        } else {
            let strings = self.strings
            profiles = FocusModesStore.presets(work: strings.presetWork, meeting: strings.presetMeeting,
                                               game: strings.presetGame)
        }
        let saved = defaults.string(forKey: DefaultsKey.focusModesActiveID).flatMap(UUID.init(uuidString:))
        activeID = saved.flatMap { id in profiles.contains(where: { $0.id == id }) ? id : nil }
    }

    func save(_ profile: FocusModeProfile) {
        var list = profiles
        var cleaned = profile
        cleaned.name = profile.name.trimmingCharacters(in: .whitespacesAndNewlines)
        cleaned.openApps = FocusModesStore.cleanedApps(profile.openApps)
        cleaned.quitApps = FocusModesStore.cleanedApps(profile.quitApps)
        if let index = list.firstIndex(where: { $0.id == profile.id }) {
            list[index] = cleaned
        } else {
            guard list.count < FocusModesStore.maximumCount else { return }
            list.append(cleaned)
        }
        store(list)
    }

    func delete(_ id: UUID) {
        if activeID == id { deactivate() }
        store(profiles.filter { $0.id != id })
    }

    private func store(_ list: [FocusModeProfile]) {
        profiles = Array(list.prefix(FocusModesStore.maximumCount))
        FocusModesStore.store(profiles, in: .standard)
    }

    private func setActive(_ id: UUID?) {
        activeID = id
        if let id {
            UserDefaults.standard.set(id.uuidString, forKey: DefaultsKey.focusModesActiveID)
        } else {
            UserDefaults.standard.removeObject(forKey: DefaultsKey.focusModesActiveID)
        }
    }

    // MARK: Switching

    func toggle(_ profile: FocusModeProfile) {
        activeID == profile.id ? deactivate() : activate(profile)
    }

    func activate(_ profile: FocusModeProfile) {
        guard AppFeature.focusModes.isAvailable else { return }
        // The apps the last mode hid are asked to come back here, but still
        // read as hidden for a moment; the new mode has to count them in.
        let returning = Set(hiddenApps.map(\.processIdentifier))
        if activeID != nil { deactivate(announce: false) }
        setActive(profile.id)

        let workspace = NSWorkspace.shared
        let own = ProcessInfo.processInfo.processIdentifier
        let running = workspace.runningApplications
        let quitting = Set(FocusModesStore.cleanedApps(profile.quitApps))
        for app in running where app.processIdentifier != own {
            if let id = app.bundleIdentifier, quitting.contains(id) { app.terminate() }
        }

        let opening = FocusModesStore.cleanedApps(profile.openApps)
        var launched = false
        for id in opening {
            if let app = running.first(where: { $0.bundleIdentifier == id && !$0.isTerminated }) {
                if app.isHidden { app.unhide() }
                continue
            }
            guard let url = workspace.urlForApplication(withBundleIdentifier: id) else { continue }
            let configuration = NSWorkspace.OpenConfiguration()
            configuration.activates = false
            workspace.openApplication(at: url, configuration: configuration, completionHandler: nil)
            launched = true
        }

        if profile.hideOthers {
            let regular = running.filter {
                $0.activationPolicy == .regular && !$0.isTerminated
                    && (!$0.isHidden || returning.contains($0.processIdentifier))
                    && $0.processIdentifier != own
            }
            let hide = Set(FocusModesStore.appsToHide(
                running: regular.compactMap(\.bundleIdentifier),
                opening: opening + Array(quitting),
                front: workspace.frontmostApplication?.bundleIdentifier,
                own: Bundle.main.bundleIdentifier))
            for app in regular {
                guard let id = app.bundleIdentifier, hide.contains(id) else { continue }
                if app.hide() { hiddenApps.append(app) }
            }
        }

        if let layoutID = profile.layoutID,
           let saved = WindowOrganizerLayouts.load().first(where: { $0.id == layoutID }) {
            // Apps just opened need a moment before their windows exist.
            let work = DispatchWorkItem { [weak self] in
                self?.layoutWork = nil
                Self.apply(saved)
            }
            layoutWork = work
            DispatchQueue.main.asyncAfter(deadline: .now() + (launched ? 2.0 : 0.1), execute: work)
        }

        ShortcutsAppRunner.run(profile.startShortcut)
        QuickToolHUD.show(icon: profile.symbol, message: String(format: strings.activeFormat, profile.name))
    }

    func deactivate() {
        deactivate(announce: true)
    }

    private func deactivate(announce: Bool) {
        let profile = activeProfile
        layoutWork?.cancel()
        layoutWork = nil
        restoreHiddenApps()
        setActive(nil)
        guard let profile else { return }
        ShortcutsAppRunner.run(profile.endShortcut)
        if announce {
            QuickToolHUD.show(icon: profile.symbol, message: strings.stop)
        }
    }

    private func restoreHiddenApps() {
        for app in hiddenApps where !app.isTerminated {
            app.unhide()
        }
        hiddenApps.removeAll()
    }

    /// Puts the windows of a layout saved in the window organizer back in
    /// place, matching them by app and title like the organizer does.
    private static func apply(_ saved: SavedWindowLayout) {
        guard AppFeature.windowLayout.isAvailable, AXIsProcessTrusted() else { return }
        let snapshot = WindowEnumerator.snapshot()
        var bundleIDs: [pid_t: String] = [:]
        for app in snapshot.runningApps {
            if let bundleID = app.bundleIdentifier { bundleIDs[app.pid] = bundleID }
        }
        let own = ProcessInfo.processInfo.processIdentifier
        DispatchQueue.global(qos: .userInitiated).async {
            let windows = WindowEnumerator.listWindowsForOrganizer(snapshot: snapshot).filter {
                $0.isOnScreen && !$0.isAppHidden && !$0.isMinimized && !$0.isFullscreen
                    && $0.windowID != nil && $0.windowOwnerPID != own
            }
            DispatchQueue.main.async {
                let screens = NSScreen.screens
                let displays = screens.map { CGDisplayBounds($0.displayID) }
                let candidates = windows.map {
                    WindowOrganizerCandidate(bundleID: bundleIDs[$0.pid] ?? "", title: $0.title)
                }
                for pair in WindowOrganizerLayouts.match(saved.windows, to: candidates) {
                    let target = saved.windows[pair.saved]
                    guard let index = WindowLayoutGeometry.organizerDisplay(for: target.frame, in: displays)
                    else { continue }
                    WindowLayoutService.shared.organize(windows[pair.candidate], in: target.frame.integral,
                                                        on: screens[index].displayID, resizing: true)
                }
            }
        }
    }

    // MARK: Menu bar panel

    /// The panel tile's menu: every mode, a check on the one that is on, and
    /// a way to turn it off.
    func showMenu() {
        let menu = NSMenu()
        var actions: [MenuAction] = []
        for profile in profiles {
            let action = MenuAction { [weak self] in self?.toggle(profile) }
            actions.append(action)
            let item = NSMenuItem(title: profile.name, action: #selector(MenuAction.run), keyEquivalent: "")
            item.target = action
            item.image = NSImage(systemSymbolName: profile.symbol, accessibilityDescription: nil)
            item.state = profile.id == activeID ? .on : .off
            menu.addItem(item)
        }
        if profiles.isEmpty {
            let item = NSMenuItem(title: strings.empty, action: nil, keyEquivalent: "")
            item.isEnabled = false
            menu.addItem(item)
        }
        if activeID != nil {
            menu.addItem(.separator())
            let action = MenuAction { [weak self] in self?.deactivate() }
            actions.append(action)
            let item = NSMenuItem(title: strings.stop, action: #selector(MenuAction.run), keyEquivalent: "")
            item.target = action
            menu.addItem(item)
        }
        // popUp returns once the menu closes; the actions live until then.
        menu.popUp(positioning: nil, at: NSEvent.mouseLocation, in: nil)
        withExtendedLifetime(actions) {}
    }
}

private final class MenuAction: NSObject {
    private let handler: () -> Void

    init(_ handler: @escaping () -> Void) {
        self.handler = handler
    }

    @objc func run() {
        handler()
    }
}
