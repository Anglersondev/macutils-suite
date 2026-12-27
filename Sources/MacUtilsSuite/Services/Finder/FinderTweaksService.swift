// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import ApplicationServices
import Combine

/// One on or off Finder preference: where it lives, what "on" stores, and
/// what macOS does while nothing is saved.
enum FinderTweak: String, CaseIterable {
    case tabBar, foldersInTabs, pathBar, statusBar, fullPathInTitle
    case foldersFirst, foldersFirstOnDesktop
    case showExtensions, showHidden, noExtensionWarning, searchCurrentFolder, emptyTrashAfter30Days
    case noDSStoreOnNetwork, noDSStoreOnUSB

    var domain: String {
        switch self {
        case .showExtensions: return FinderPreferences.globalDomain
        case .noDSStoreOnNetwork, .noDSStoreOnUSB: return FinderPreferences.desktopServicesDomain
        default: return FinderPreferences.finderDomain
        }
    }

    var key: String {
        switch self {
        case .tabBar: return "ShowTabView"
        case .foldersInTabs: return "FinderSpawnTab"
        case .pathBar: return "ShowPathbar"
        case .statusBar: return "ShowStatusBar"
        case .fullPathInTitle: return "_FXShowPosixPathInTitle"
        case .foldersFirst: return "_FXSortFoldersFirst"
        case .foldersFirstOnDesktop: return "_FXSortFoldersFirstOnDesktop"
        case .showExtensions: return "AppleShowAllExtensions"
        case .showHidden: return "AppleShowAllFiles"
        case .noExtensionWarning: return "FXEnableExtensionChangeWarning"
        case .searchCurrentFolder: return "FXDefaultSearchScope"
        case .emptyTrashAfter30Days: return "FXRemoveOldTrashItems"
        case .noDSStoreOnNetwork: return "DSDontWriteNetworkStores"
        case .noDSStoreOnUSB: return "DSDontWriteUSBStores"
        }
    }

    /// The value written while the tweak is on, and while it is off.
    func stored(_ on: Bool) -> Any {
        switch self {
        case .noExtensionWarning: return !on
        case .searchCurrentFolder: return on ? "SCcf" : "SCev"
        default: return on
        }
    }

    /// Reads a saved value back as on or off; nil means macOS's own default.
    func isOn(_ value: Any?) -> Bool {
        switch self {
        case .noExtensionWarning:
            return (value as? Bool).map { !$0 } ?? false
        case .searchCurrentFolder:
            return (value as? String) == "SCcf"
        case .foldersInTabs:
            return (value as? Bool) ?? true
        default:
            return (value as? Bool) ?? false
        }
    }

    /// Changes Finder reads only when it starts.
    var needsFinderRestart: Bool {
        switch self {
        case .noDSStoreOnNetwork, .noDSStoreOnUSB: return false
        default: return true
        }
    }
}

/// A Finder setting with a few named values.
enum FinderChoice: String, CaseIterable {
    case viewStyle, groupBy, newWindowTarget

    var key: String {
        switch self {
        case .viewStyle: return "FXPreferredViewStyle"
        case .groupBy: return "FXPreferredGroupBy"
        case .newWindowTarget: return "NewWindowTarget"
        }
    }

    /// The value macOS uses while nothing is saved.
    var systemDefault: String {
        switch self {
        case .viewStyle: return "icnv"
        case .groupBy: return "None"
        case .newWindowTarget: return "PfAF"
        }
    }
}

/// Reads and writes another app's preferences through cfprefsd, the same
/// way `defaults` does, so a running Finder never clobbers them.
enum FinderPreferences {
    static let finderDomain = "com.apple.finder"
    static let globalDomain = "NSGlobalDomain"
    static let desktopServicesDomain = "com.apple.desktopservices"

    static func read(_ key: String, domain: String) -> Any? {
        if domain == globalDomain {
            return CFPreferencesCopyValue(key as CFString, kCFPreferencesAnyApplication,
                                          kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
        }
        return CFPreferencesCopyAppValue(key as CFString, domain as CFString)
    }

    /// Nil removes the key, which hands the choice back to macOS.
    static func write(_ value: Any?, key: String, domain: String) {
        let property: CFPropertyList? = value.map { $0 as AnyObject }
        if domain == globalDomain {
            CFPreferencesSetValue(key as CFString, property, kCFPreferencesAnyApplication,
                                  kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
            CFPreferencesSynchronize(kCFPreferencesAnyApplication, kCFPreferencesCurrentUser,
                                     kCFPreferencesAnyHost)
        } else {
            CFPreferencesSetAppValue(key as CFString, property, domain as CFString)
            CFPreferencesAppSynchronize(domain as CFString)
        }
    }
}

/// A preference and the value it should hold. Nil removes the key.
struct FinderSetting {
    let key: String
    let domain: String
    let value: Any?
}

/// Finder your way. Writes Finder's own preferences, remembers what each one
/// held before its first change, and puts every one back when the feature
/// is uninstalled. New windows get a fixed size from an Accessibility
/// observer on Finder, so nothing polls.
final class FinderTweaksService: ObservableObject {
    static let shared = FinderTweaksService()

    @Published private(set) var tweaks: [FinderTweak: Bool] = [:]
    @Published private(set) var choices: [FinderChoice: String] = [:]
    @Published private(set) var libraryVisible = false
    /// A change Finder reads only at launch is waiting for a restart.
    @Published private(set) var needsRestart = false

    private let sizer = FinderWindowSizer()
    private static let finderBundleID = "com.apple.finder"
    private static let originalLibraryKey = "library"
    private static let absent = "__absent__"

    private init() {}

    /// Starts or stops the window observer, or puts Finder back when the
    /// feature leaves. Touches the shared service only when there is work.
    static func syncWithPreferences() {
        if AppFeature.finderTweaks.isAvailable {
            shared.syncWindowSizer()
        } else {
            if hasOriginals { shared.restoreOriginals() }
            if let existing = sharedIfLoaded { existing.sizer.stop() }
        }
    }

    private static var sharedIfLoaded: FinderTweaksService? { loaded ? shared : nil }
    private static var loaded = false

    private static var hasOriginals: Bool {
        !(UserDefaults.standard.dictionary(forKey: DefaultsKey.finderTweaksOriginals) ?? [:]).isEmpty
    }

    func syncWindowSizer() {
        Self.loaded = true
        let defaults = UserDefaults.standard
        if AppFeature.finderTweaks.isAvailable, defaults.bool(forKey: DefaultsKey.finderWindowSizeEnabled) {
            sizer.start()
        } else {
            sizer.stop()
        }
    }

    /// Reads what Finder holds now, for the Settings page.
    func reload() {
        Self.loaded = true
        var tweaks: [FinderTweak: Bool] = [:]
        for tweak in FinderTweak.allCases {
            tweaks[tweak] = tweak.isOn(FinderPreferences.read(tweak.key, domain: tweak.domain))
        }
        var choices: [FinderChoice: String] = [:]
        for choice in FinderChoice.allCases {
            choices[choice] = (FinderPreferences.read(choice.key, domain: FinderPreferences.finderDomain) as? String)
                ?? choice.systemDefault
        }
        if choices[.newWindowTarget] == "PfLo",
           let path = FinderPreferences.read("NewWindowTargetPath", domain: FinderPreferences.finderDomain) as? String,
           URL(string: path)?.standardizedFileURL.path == Self.downloadsURL.standardizedFileURL.path {
            choices[.newWindowTarget] = Self.downloadsTarget
        }
        if self.tweaks != tweaks { self.tweaks = tweaks }
        if self.choices != choices { self.choices = choices }
        let visible = !Self.libraryIsHidden()
        if libraryVisible != visible { libraryVisible = visible }
    }

    func set(_ tweak: FinderTweak, _ on: Bool) {
        remember(tweak.key, domain: tweak.domain)
        FinderPreferences.write(tweak.stored(on), key: tweak.key, domain: tweak.domain)
        tweaks[tweak] = on
        if tweak.needsFinderRestart { needsRestart = true }
    }

    /// Downloads is a folder target, so it is stored as "other folder" with
    /// its path; the picker shows it under its own name.
    static let downloadsTarget = "downloads"
    private static var downloadsURL: URL {
        FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Downloads")
    }

    func set(_ choice: FinderChoice, _ value: String) {
        let domain = FinderPreferences.finderDomain
        remember(choice.key, domain: domain)
        if choice == .newWindowTarget {
            remember("NewWindowTargetPath", domain: domain)
            let target: String
            let path: String?
            switch value {
            case "PfHm": target = "PfHm"; path = URL(fileURLWithPath: NSHomeDirectory()).absoluteString
            case "PfDe":
                target = "PfDe"
                path = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first?.absoluteString
            case "PfDo":
                target = "PfDo"
                path = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?.absoluteString
            case Self.downloadsTarget: target = "PfLo"; path = Self.downloadsURL.absoluteString
            default: target = "PfAF"; path = nil
            }
            FinderPreferences.write(target, key: choice.key, domain: domain)
            FinderPreferences.write(path, key: "NewWindowTargetPath", domain: domain)
        } else {
            FinderPreferences.write(value, key: choice.key, domain: domain)
        }
        choices[choice] = value
        needsRestart = true
    }

    func setLibraryVisible(_ visible: Bool) {
        var originals = Self.originals
        if originals[Self.originalLibraryKey] == nil {
            originals[Self.originalLibraryKey] = ["hidden": Self.libraryIsHidden()]
            Self.originals = originals
        }
        Self.setLibraryHidden(!visible)
        libraryVisible = !Self.libraryIsHidden()
    }

    /// Finder reads most of its settings only at launch.
    func restartFinder() {
        needsRestart = false
        let managed = Self.originals.keys.compactMap { id -> FinderSetting? in
            guard let (key, domain) = Self.preference(from: id) else { return nil }
            return FinderSetting(key: key, domain: domain, value: FinderPreferences.read(key, domain: domain))
        }
        let quitting = Self.askFinderToQuit()
        Self.finishRelaunch(of: quitting, keeping: managed) { [weak self] relaunched in
            // Finder stays open while it copies files. The button stays too.
            if !relaunched { self?.needsRestart = true }
        }
    }

    /// Finder is asked to leave, never killed: that would cut a copy in
    /// progress in half. While it is busy it refuses and says why.
    private static func askFinderToQuit() -> [pid_t] {
        let running = NSRunningApplication.runningApplications(withBundleIdentifier: finderBundleID)
        running.forEach { $0.terminate() }
        return running.map(\.processIdentifier)
    }

    private static func hasQuit(_ processes: [pid_t]) -> Bool {
        processes.allSatisfy { kill($0, 0) != 0 }
    }

    private static func finishRelaunch(of processes: [pid_t], keeping preferences: [FinderSetting],
                                       checksLeft: Int = 10, completion: @escaping (Bool) -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            if hasQuit(processes) {
                openFinder(keeping: preferences, replacing: processes)
                completion(true)
            } else if checksLeft > 1 {
                finishRelaunch(of: processes, keeping: preferences, checksLeft: checksLeft - 1, completion: completion)
            } else {
                completion(false)
            }
        }
    }

    /// Finder can save the settings it still had in memory on its way out,
    /// so the chosen ones go in again before it reads them.
    private static func openFinder(keeping preferences: [FinderSetting], replacing processes: [pid_t]) {
        for preference in preferences {
            FinderPreferences.write(preference.value, key: preference.key, domain: preference.domain)
        }
        let running = NSRunningApplication.runningApplications(withBundleIdentifier: finderBundleID)
        guard running.allSatisfy({ processes.contains($0.processIdentifier) }) else { return }
        Shell.run("/usr/bin/open", ["-g", "/System/Library/CoreServices/Finder.app"])
    }

    // MARK: Two windows side by side

    /// Two Finder windows, each on one half of the screen under the pointer.
    func openSideBySide() {
        let screen = NSScreen.screens.first { NSMouseInRect(NSEvent.mouseLocation, $0.frame, false) }
            ?? NSScreen.main
        guard let screen, let primary = NSScreen.screens.first else { return }
        let visible = screen.visibleFrame
        // Finder's bounds count from the top-left of the primary screen.
        let top = Int(primary.frame.maxY - visible.maxY)
        let bottom = Int(primary.frame.maxY - visible.minY)
        let left = Int(visible.minX)
        let middle = Int(visible.midX)
        let right = Int(visible.maxX)
        let source = """
        tell application "Finder"
            activate
            set leftWindow to make new Finder window
            set bounds of leftWindow to {\(left), \(top), \(middle), \(bottom)}
            set rightWindow to make new Finder window
            set bounds of rightWindow to {\(middle), \(top), \(right), \(bottom)}
        end tell
        """
        DispatchQueue.global(qos: .userInitiated).async {
            var error: NSDictionary?
            NSAppleScript(source: source)?.executeAndReturnError(&error)
        }
    }

    // MARK: Originals

    private static var originals: [String: Any] {
        get { UserDefaults.standard.dictionary(forKey: DefaultsKey.finderTweaksOriginals) ?? [:] }
        set {
            if newValue.isEmpty {
                UserDefaults.standard.removeObject(forKey: DefaultsKey.finderTweaksOriginals)
            } else {
                UserDefaults.standard.set(newValue, forKey: DefaultsKey.finderTweaksOriginals)
            }
        }
    }

    private static func originalKey(_ key: String, domain: String) -> String { "\(domain)|\(key)" }

    /// The preference behind a saved original; nil for the Library folder,
    /// which is not one.
    private static func preference(from id: String) -> (key: String, domain: String)? {
        let parts = id.split(separator: "|", maxSplits: 1).map(String.init)
        return parts.count == 2 ? (parts[1], parts[0]) : nil
    }

    /// Saves what a key held before its first change, absent included.
    private func remember(_ key: String, domain: String) {
        var originals = Self.originals
        let id = Self.originalKey(key, domain: domain)
        guard originals[id] == nil else { return }
        originals[id] = FinderPreferences.read(key, domain: domain) ?? Self.absent
        Self.originals = originals
    }

    /// Puts back every value changed since install, then restarts Finder
    /// once so it reads them. `waits` is for an app about to leave, which
    /// has no later moment to open Finder again.
    func restoreOriginals(waits: Bool = false) {
        let originals = Self.originals
        guard !originals.isEmpty else { return }
        var restored: [FinderSetting] = []
        var finderChanged = false
        for (id, value) in originals {
            if id == Self.originalLibraryKey {
                if let hidden = (value as? [String: Any])?["hidden"] as? Bool { Self.setLibraryHidden(hidden) }
                continue
            }
            guard let (key, domain) = Self.preference(from: id) else { continue }
            let stored: Any? = (value as? String) == Self.absent ? nil : value
            FinderPreferences.write(stored, key: key, domain: domain)
            restored.append(FinderSetting(key: key, domain: domain, value: stored))
            if domain != FinderPreferences.desktopServicesDomain { finderChanged = true }
        }
        Self.originals = [:]
        needsRestart = false
        guard finderChanged else { return }
        let quitting = Self.askFinderToQuit()
        guard waits else {
            Self.finishRelaunch(of: quitting, keeping: restored) { _ in }
            return
        }
        for _ in 0..<30 where !Self.hasQuit(quitting) { usleep(100_000) }
        if Self.hasQuit(quitting) { Self.openFinder(keeping: restored, replacing: quitting) }
    }

    // MARK: Library folder

    private static var libraryURL: URL {
        URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Library", isDirectory: true)
    }

    private static func libraryIsHidden() -> Bool {
        (try? libraryURL.resourceValues(forKeys: [.isHiddenKey]).isHidden) ?? true
    }

    private static func setLibraryHidden(_ hidden: Bool) {
        var url = libraryURL
        var values = URLResourceValues()
        values.isHidden = hidden
        try? url.setResourceValues(values)
    }

    // MARK: Window size

    /// The front Finder window's size, to start from what the person sees.
    func frontWindowSize() -> CGSize? { sizer.frontWindowSize() }
}

/// Gives every new Finder browser window the chosen size. An Accessibility
/// observer on Finder reports each window as it opens; nothing runs between.
final class FinderWindowSizer {
    private var observer: AXObserver?
    private var observedPID: pid_t = 0
    private var launchObserver: NSObjectProtocol?

    func start() {
        guard AXIsProcessTrusted() else { stop(); return }
        if launchObserver == nil {
            launchObserver = NSWorkspace.shared.notificationCenter.addObserver(
                forName: NSWorkspace.didLaunchApplicationNotification, object: nil, queue: .main
            ) { [weak self] note in
                guard let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
                      app.bundleIdentifier == "com.apple.finder" else { return }
                self?.attach(to: app.processIdentifier)
            }
        }
        if let finder = NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.finder").first {
            attach(to: finder.processIdentifier)
        }
    }

    func stop() {
        if let launchObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(launchObserver)
        }
        launchObserver = nil
        detach()
    }

    /// A Finder that has just started may not answer Accessibility yet, and a
    /// failed attempt used to leave new windows unsized until the next sync.
    /// Four one-shot retries, then nothing.
    private func attach(to pid: pid_t, attempt: Int = 0) {
        guard pid != observedPID || observer == nil else { return }
        detach()
        if observe(pid) || attempt >= 4 { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5 * Double(attempt + 1)) { [weak self] in
            guard let self, self.launchObserver != nil, self.observer == nil,
                  NSRunningApplication(processIdentifier: pid)?.bundleIdentifier == "com.apple.finder"
            else { return }
            self.attach(to: pid, attempt: attempt + 1)
        }
    }

    private func observe(_ pid: pid_t) -> Bool {
        var created: AXObserver?
        let callback: AXObserverCallback = { _, element, _, refcon in
            guard let refcon else { return }
            let sizer = Unmanaged<FinderWindowSizer>.fromOpaque(refcon).takeUnretainedValue()
            sizer.windowOpened(element)
        }
        guard AXObserverCreate(pid, callback, &created) == .success, let created else { return false }
        let app = AXUIElementCreateApplication(pid)
        let refcon = Unmanaged.passUnretained(self).toOpaque()
        guard AXObserverAddNotification(created, app, kAXWindowCreatedNotification as CFString, refcon) == .success
        else { return false }
        CFRunLoopAddSource(CFRunLoopGetMain(), AXObserverGetRunLoopSource(created), .defaultMode)
        observer = created
        observedPID = pid
        return true
    }

    private func detach() {
        if let observer {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), AXObserverGetRunLoopSource(observer), .defaultMode)
        }
        observer = nil
        observedPID = 0
    }

    private func windowOpened(_ window: AXUIElement) {
        guard isBrowserWindow(window) else { return }
        apply(to: window)
        // Finder may still settle its own frame right after the window
        // appears; a second pass a moment later wins that race.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
            self?.apply(to: window)
        }
    }

    /// Only browser windows: they have a toolbar or a sidebar. Get Info,
    /// copy progress and alerts keep the size Finder gives them.
    private func isBrowserWindow(_ window: AXUIElement) -> Bool {
        guard stringAttribute(window, kAXSubroleAttribute) == kAXStandardWindowSubrole as String else {
            return false
        }
        var children: CFTypeRef?
        guard AXUIElementCopyAttributeValue(window, kAXChildrenAttribute as CFString, &children) == .success,
              let list = children as? [AXUIElement] else { return false }
        return list.contains {
            let role = stringAttribute($0, kAXRoleAttribute)
            return role == kAXToolbarRole as String || role == kAXSplitGroupRole as String
        }
    }

    private func apply(to window: AXUIElement) {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: DefaultsKey.finderWindowSizeEnabled) else { return }
        let screen = NSScreen.screens.first { NSMouseInRect(NSEvent.mouseLocation, $0.frame, false) }
            ?? NSScreen.main
        guard let screen, let primary = NSScreen.screens.first else { return }
        let visible = screen.visibleFrame
        let width = min(max(defaults.double(forKey: DefaultsKey.finderWindowWidth), 480), visible.width)
        let height = min(max(defaults.double(forKey: DefaultsKey.finderWindowHeight), 320), visible.height)
        var size = CGSize(width: width, height: height)
        if let value = AXValueCreate(.cgSize, &size) {
            AXUIElementSetAttributeValue(window, kAXSizeAttribute as CFString, value)
        }
        // Accessibility positions count down from the top of the primary screen.
        var origin: CGPoint
        if defaults.string(forKey: DefaultsKey.finderWindowPlacement) == "finder",
           let current = position(of: window) {
            let topLimit = primary.frame.maxY - visible.maxY
            let bottomLimit = primary.frame.maxY - visible.minY - height
            let leftLimit = visible.minX
            let rightLimit = visible.maxX - width
            origin = CGPoint(x: min(max(current.x, leftLimit), max(leftLimit, rightLimit)),
                             y: min(max(current.y, topLimit), max(topLimit, bottomLimit)))
        } else {
            origin = CGPoint(x: visible.midX - width / 2,
                             y: primary.frame.maxY - visible.midY - height / 2)
        }
        if let value = AXValueCreate(.cgPoint, &origin) {
            AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, value)
        }
    }

    func frontWindowSize() -> CGSize? {
        guard AXIsProcessTrusted(),
              let finder = NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.finder").first
        else { return nil }
        let app = AXUIElementCreateApplication(finder.processIdentifier)
        var windows: CFTypeRef?
        guard AXUIElementCopyAttributeValue(app, kAXWindowsAttribute as CFString, &windows) == .success,
              let list = windows as? [AXUIElement],
              let window = list.first(where: isBrowserWindow) else { return nil }
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(window, kAXSizeAttribute as CFString, &value) == .success,
              let value, CFGetTypeID(value) == AXValueGetTypeID() else { return nil }
        var size = CGSize.zero
        guard AXValueGetValue(value as! AXValue, .cgSize, &size) else { return nil }
        return size
    }

    private func position(of window: AXUIElement) -> CGPoint? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(window, kAXPositionAttribute as CFString, &value) == .success,
              let value, CFGetTypeID(value) == AXValueGetTypeID() else { return nil }
        var point = CGPoint.zero
        guard AXValueGetValue(value as! AXValue, .cgPoint, &point) else { return nil }
        return point
    }

    private func stringAttribute(_ element: AXUIElement, _ name: String) -> String? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, name as CFString, &value) == .success else { return nil }
        return value as? String
    }
}
