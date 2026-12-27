// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import ImageIO
import IOKit.pwr_mgt

/// Runs a shortcut of the Shortcuts app by name, away from the main thread.
/// Presentation mode and the modes use it for what macOS has no public API
/// for, such as turning a Focus on or off.
enum ShortcutsAppRunner {
    static func run(_ name: String) {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        DispatchQueue.global(qos: .utility).async {
            _ = BoundedProcessRunner.run("/usr/bin/shortcuts", ["run", name],
                                         timeout: 60, maxOutputBytes: 4096)
        }
    }

    /// The same while this app is quitting. Work left on a queue dies with the
    /// process, so the shortcut starts at once in a session of its own.
    static func runBeforeQuit(_ name: String) {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        _ = try? DetachedProcess.spawn("/usr/bin/shortcuts", ["run", name])
    }
}

/// Presentation mode: one switch before sharing the screen. It covers the
/// desktop icons with the wallpaper, hides the Dock, hides the other apps and
/// keeps the display on, and puts every one of those back when it ends,
/// even after a crash for the Dock.
///
/// Nothing runs while it is off. On, it holds one cover window per display
/// and one power assertion.
final class PresentationModeService: ObservableObject {
    static let shared = PresentationModeService()
    private(set) static var isLoaded = false

    @Published private(set) var isActive = false
    @Published private(set) var shortcutRegistrationFailed = false

    private let hotkey = QuickToolHotkey(id: 95)
    private lazy var dockHold = DockAutohideHold(markerKey: DefaultsKey.presentationRestoreDockAutohide,
                                                 heldValue: true)
    private var covers: [NSWindow] = []
    /// Whether this session hides the desktop icons.
    private var coversIcons = false
    private var hiddenApps: [NSRunningApplication] = []
    private var displayAssertion: IOPMAssertionID?
    private var observers: [NSObjectProtocol] = []

    private init() {
        Self.isLoaded = true
        hotkey.onPress = { [weak self] in self?.toggle() }
    }

    static func syncWithPreferences() {
        // A Dock left hidden by a crash is put back even when the feature
        // has since been removed.
        let needsRecovery = UserDefaults.standard.bool(forKey: DefaultsKey.presentationRestoreDockAutohide)
        guard AppFeature.presentationMode.isAvailable || isLoaded || needsRecovery else { return }
        shared.sync()
    }

    private func sync() {
        let available = AppFeature.presentationMode.isAvailable
        let role = GlobalShortcutRole.presentationMode
        let enabled = available
            && UserDefaults.standard.bool(forKey: DefaultsKey.presentationModeShortcutEnabled)
        shortcutRegistrationFailed = !hotkey.sync(enabled: enabled, shortcut: role.savedShortcut,
                                                  storageKey: role.storageKey)
        if !available {
            stop(announce: false)
        }
        if !isActive {
            // Creating the hold restores a Dock a crash left hidden.
            dockHold.end()
        }
    }

    func toggle() {
        isActive ? stop() : start()
    }

    func start() {
        guard AppFeature.presentationMode.isAvailable, !isActive else { return }
        let defaults = UserDefaults.standard
        isActive = true

        coversIcons = defaults.bool(forKey: DefaultsKey.presentationHideDesktopIcons)
        if coversIcons { showCovers() }
        // The Dock preview may be holding the Dock open right now; taking
        // over then would restore the wrong value later.
        if defaults.bool(forKey: DefaultsKey.presentationHideDock),
           !defaults.bool(forKey: DefaultsKey.dockPreviewRestoreAutohide) {
            dockHold.begin()
        }
        if defaults.bool(forKey: DefaultsKey.presentationHideOtherApps) {
            hideOtherApps()
        }
        if defaults.bool(forKey: DefaultsKey.presentationKeepDisplayAwake) {
            keepDisplayAwake()
        }
        ShortcutsAppRunner.run(defaults.string(forKey: DefaultsKey.presentationFocusShortcutStart) ?? "")

        let center = NotificationCenter.default
        observers.append(center.addObserver(forName: NSApplication.didChangeScreenParametersNotification,
                                            object: nil, queue: .main) { [weak self] _ in
            self?.screensChanged()
        })
        observers.append(center.addObserver(forName: NSApplication.willTerminateNotification,
                                            object: nil, queue: .main) { [weak self] _ in
            self?.stop(announce: false, quitting: true)
        })
        QuickToolHUD.show(icon: "rectangle.on.rectangle.angled",
                          message: PresentationModeStrings.localized(L10n.shared.language).hudOn)
    }

    func stop() {
        stop(announce: true)
    }

    private func stop(announce: Bool, quitting: Bool = false) {
        guard isActive else { return }
        isActive = false
        for observer in observers {
            NotificationCenter.default.removeObserver(observer)
        }
        observers.removeAll()
        removeCovers()
        dockHold.end()
        for app in hiddenApps where !app.isTerminated {
            app.unhide()
        }
        hiddenApps.removeAll()
        if let displayAssertion {
            IOPMAssertionRelease(displayAssertion)
        }
        displayAssertion = nil
        let endShortcut = UserDefaults.standard.string(forKey: DefaultsKey.presentationFocusShortcutEnd) ?? ""
        quitting ? ShortcutsAppRunner.runBeforeQuit(endShortcut) : ShortcutsAppRunner.run(endShortcut)
        if announce {
            QuickToolHUD.show(icon: "rectangle.on.rectangle.angled",
                              message: PresentationModeStrings.localized(L10n.shared.language).hudOff)
        }
    }

    // MARK: Pieces

    private func hideOtherApps() {
        let own = ProcessInfo.processInfo.processIdentifier
        let front = NSWorkspace.shared.frontmostApplication?.processIdentifier
        for app in NSWorkspace.shared.runningApplications
        where app.activationPolicy == .regular && !app.isHidden
            && app.processIdentifier != own && app.processIdentifier != front {
            if app.hide() { hiddenApps.append(app) }
        }
    }

    private func keepDisplayAwake() {
        var id = IOPMAssertionID(0)
        let status = IOPMAssertionCreateWithName("PreventUserIdleDisplaySleep" as CFString,
                                                 IOPMAssertionLevel(kIOPMAssertionLevelOn),
                                                 "MacUtils Suite: presentation mode" as CFString,
                                                 &id)
        if status == kIOReturnSuccess { displayAssertion = id }
    }

    /// One borderless window per display, just above the desktop icons and
    /// below every app window, showing that display's wallpaper.
    private func showCovers() {
        let level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopIconWindow)) + 1)
        for screen in NSScreen.screens {
            let window = NSWindow(contentRect: screen.frame, styleMask: [.borderless],
                                  backing: .buffered, defer: false)
            window.level = level
            window.isReleasedWhenClosed = false
            window.ignoresMouseEvents = true
            window.hasShadow = false
            window.backgroundColor = NSWorkspace.shared.desktopImageOptions(for: screen)?[.fillColor] as? NSColor
                ?? .black
            window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
            let view = NSView(frame: NSRect(origin: .zero, size: screen.frame.size))
            view.wantsLayer = true
            view.layer?.contentsGravity = .resizeAspectFill
            view.layer?.contents = Self.wallpaper(for: screen)
            window.contentView = view
            window.setFrame(screen.frame, display: false)
            window.orderFrontRegardless()
            covers.append(window)
        }
    }

    /// Asks what was wanted, not what is up: unplugging the only display
    /// leaves no covers for a moment, and they have to return.
    private func screensChanged() {
        guard isActive, coversIcons else { return }
        removeCovers()
        showCovers()
    }

    private func removeCovers() {
        for window in covers {
            window.orderOut(nil)
            window.contentView = nil
            window.close()
        }
        covers.removeAll()
    }

    /// The wallpaper, decoded no larger than the display needs, so a 6K
    /// picture does not cost its full size in memory.
    private static func wallpaper(for screen: NSScreen) -> CGImage? {
        guard let url = NSWorkspace.shared.desktopImageURL(for: screen),
              let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        let side = max(screen.frame.width, screen.frame.height) * screen.backingScaleFactor
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: Int(min(side, 3840))
        ]
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    }
}
