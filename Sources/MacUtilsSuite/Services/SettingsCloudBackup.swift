// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation
import SystemConfiguration

/// Keeps a copy of the settings backup file in the user's iCloud Drive, only
/// while they leave it on. macOS does the syncing; the app writes a file in a
/// folder of its own and never deletes the user's files there. Uninstalling
/// leaves the folder alone, which is what makes a later restore possible.
final class SettingsCloudBackup: ObservableObject {
    static let shared = SettingsCloudBackup()

    struct Entry: Identifiable, Equatable {
        let url: URL
        let name: String
        let date: Date
        var id: URL { url }
    }

    @Published private(set) var isDriveAvailable = false
    @Published private(set) var entries: [Entry] = []
    @Published private(set) var lastBackup: Date?
    @Published private(set) var failed = false

    /// Changes gather for this long before one write.
    private static let writeDelay: TimeInterval = 30

    // Main thread only.
    private var observer: NSObjectProtocol?
    private var pendingWrite: DispatchWorkItem?
    // Only touched on `queue`: file access in iCloud Drive can stall.
    private let queue = DispatchQueue(label: "dev.anglerson.macutilssuite.settings-cloud-backup", qos: .utility)
    private var lastWritten: [String: Any]?

    private init() {}

    private var isEnabled: Bool { UserDefaults.standard.bool(forKey: DefaultsKey.settingsCloudBackupEnabled) }

    func start() {
        guard observer == nil else { return }
        observer = DefaultsChangeObserver.observe { [weak self] in self?.settingsChanged() }
        settingsChanged()
    }

    /// The switch in Advanced settings. A file already there may be the only
    /// good copy from before a reinstall, so it is kept under a dated name.
    func setEnabled(_ enabled: Bool) {
        UserDefaults.standard.set(enabled, forKey: DefaultsKey.settingsCloudBackupEnabled)
        pendingWrite?.cancel()
        pendingWrite = nil
        failed = false
        guard enabled else { return }
        queue.async { [self] in write(keepingCurrent: true, force: true) }
    }

    /// Writes what is still waiting before the app quits.
    func flush() {
        guard let pendingWrite else { return }
        pendingWrite.cancel()
        self.pendingWrite = nil
        guard isEnabled else { return }
        let finished = DispatchSemaphore(value: 0)
        queue.async { [self] in
            write(keepingCurrent: false, force: false)
            finished.signal()
        }
        // iCloud Drive can stall; quitting must not wait on it for long.
        _ = finished.wait(timeout: .now() + 2)
    }

    func refresh() {
        queue.async { [self] in publishState(failed: nil) }
    }

    /// Reads one copy, downloading it first when iCloud holds only the name.
    func read(_ entry: Entry, completion: @escaping ([String: Any]?) -> Void) {
        queue.async {
            let settings = SettingsBackup.readSettings(at: entry.url)
            DispatchQueue.main.async { completion(settings) }
        }
    }

    /// Keeps the current file under a dated name before a restore replaces
    /// the settings it was made from.
    func keepCurrentBeforeRestore(completion: @escaping () -> Void) {
        queue.async { [self] in
            if let folder = Self.folder() { keepCurrent(in: folder, always: true) }
            DispatchQueue.main.async(execute: completion)
        }
    }

    // MARK: - Writing

    private func settingsChanged() {
        guard isEnabled, pendingWrite == nil else { return }
        let work = DispatchWorkItem { [weak self] in
            guard let self else { return }
            self.pendingWrite = nil
            self.queue.async { self.write(keepingCurrent: false, force: false) }
        }
        pendingWrite = work
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.writeDelay, execute: work)
    }

    private func write(keepingCurrent: Bool, force: Bool) {
        let settings = Self.currentSettings()
        if !force, let lastWritten, SettingsCloudBackupSupport.sameSettings(settings, lastWritten) { return }
        guard let folder = Self.folder() else {
            publishState(failed: true)
            return
        }
        keepCurrent(in: folder, always: keepingCurrent)
        let target = folder.appendingPathComponent(SettingsCloudBackupSupport.currentName(base: Self.baseName()))
        let written = SettingsBackup.write(to: target)
        if written { lastWritten = settings }
        publishState(failed: !written)
    }

    private func keepCurrent(in folder: URL, always: Bool) {
        let manager = FileManager.default
        let base = Self.baseName()
        let current = folder.appendingPathComponent(SettingsCloudBackupSupport.currentName(base: base))
        guard let modified = Self.modificationDate(current),
              always || SettingsCloudBackupSupport.keepsCopy(modified: modified, now: Date()) else { return }
        let copy = folder.appendingPathComponent(SettingsCloudBackupSupport.copyName(base: base, date: modified))
        if !manager.fileExists(atPath: copy.path) { try? manager.copyItem(at: current, to: copy) }
        let names = (try? manager.contentsOfDirectory(atPath: folder.path)) ?? []
        for name in SettingsCloudBackupSupport.copiesToRemove(from: names, base: base) {
            try? manager.removeItem(at: folder.appendingPathComponent(name))
        }
    }

    private func publishState(failed: Bool?) {
        let folder = Self.folder()
        let entries = folder.map(Self.entries(in:)) ?? []
        let current = folder.flatMap {
            Self.modificationDate($0.appendingPathComponent(
                SettingsCloudBackupSupport.currentName(base: Self.baseName())))
        }
        DispatchQueue.main.async { [self] in
            isDriveAvailable = folder != nil
            self.entries = entries
            lastBackup = current
            if let failed { self.failed = failed }
        }
    }

    // MARK: - Files

    private static func currentSettings() -> [String: Any] {
        let payload = SettingsBackupSupport.payload(appVersion: AppInfo.version) {
            UserDefaults.standard.object(forKey: $0)
        }
        return payload[SettingsBackupSupport.settingsKey] as? [String: Any] ?? [:]
    }

    /// nil when iCloud Drive is off: a plain folder left behind there would
    /// look like a backup and never leave this Mac.
    private static func folder() -> URL? {
        let drive = SettingsCloudBackupSupport.driveURL(home: FileManager.default.homeDirectoryForCurrentUser)
        guard (try? drive.resourceValues(forKeys: [.isUbiquitousItemKey]))?.isUbiquitousItem == true else { return nil }
        return SettingsCloudBackupSupport.folder(in: drive, isDeveloperBuild: AppInfo.isDeveloperBuild)
    }

    private static func baseName() -> String {
        SettingsCloudBackupSupport.baseName(computerName: SCDynamicStoreCopyComputerName(nil, nil) as String?)
    }

    private static func modificationDate(_ url: URL) -> Date? {
        (try? FileManager.default.attributesOfItem(atPath: url.path))?[.modificationDate] as? Date
    }

    private static func entries(in folder: URL) -> [Entry] {
        let urls = (try? FileManager.default.contentsOfDirectory(
            at: folder, includingPropertiesForKeys: nil, options: .skipsHiddenFiles)) ?? []
        return urls.filter { $0.pathExtension == "plist" }
            .compactMap { url in
                modificationDate(url).map {
                    Entry(url: url, name: url.deletingPathExtension().lastPathComponent, date: $0)
                }
            }
            .sorted { $0.date > $1.date }
    }
}
