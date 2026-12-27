// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import Combine
import Darwin
import UniformTypeIdentifiers

/// Mac screenshots, supercharged. macOS keeps doing the capturing with the
/// user's own ⌘⇧3, ⌘⇧4 and ⌘⇧5; this only watches the folder those save to
/// and shows a panel of actions for each new capture. The watch is a kernel
/// vnode source on one folder: no timer, no polling, nothing at rest. The
/// floating thumbnail, which holds the file back for seconds, is turned off
/// while installed and put back exactly as it was afterwards.
final class SystemCaptureService: ObservableObject {
    static let shared = SystemCaptureService()

    static let captureDomain = "com.apple.screencapture"
    static let thumbnailKey = "show-thumbnail"
    private static let locationKey = "location"
    /// Written by screencapture on every screenshot and recording it saves.
    private static let captureAttribute = "com.apple.metadata:kMDItemIsScreenCapture"
    private static let nativeCaptureAttribute = "com.apple.metadata:kMDItemScreenCaptureType"
    private static let absent = "__absent__"

    @Published private(set) var folder: URL?

    private let queue = DispatchQueue(label: "dev.anglerson.macutilssuite.system-captures", qos: .utility)
    private var source: DispatchSourceFileSystemObject?
    /// Names already in the folder, read and written on `queue` only.
    private var known: Set<String> = []
    private var armedAt = Date()
    private var scanWork: DispatchWorkItem?
    private var overlay: SystemCaptureOverlayController?
    private var expandedPreview: SystemCaptureOverlayController?
    private var locationObserver: CaptureLocationObserver?

    private init() {}

    func syncWithPreferences() {
        let installed = AppFeature.systemCaptures.isAvailable
        let hideThumbnail = installed
            && UserDefaults.standard.bool(forKey: DefaultsKey.systemCapturesHideThumbnail)
        Self.setThumbnailHidden(hideThumbnail)
        if installed {
            watch(Self.captureFolder())
            if locationObserver == nil {
                locationObserver = CaptureLocationObserver(domain: Self.captureDomain, key: Self.locationKey) {
                    [weak self] in self?.syncWithPreferences()
                }
            }
        } else {
            locationObserver = nil
            stopWatching()
            overlay?.close()
            overlay = nil
            expandedPreview?.close()
        }
    }

    /// Puts the floating thumbnail back as it was before the first change.
    static func restoreOriginalThumbnail() {
        setThumbnailHidden(false)
    }

    func revealFolder() {
        guard let folder else { return }
        NSWorkspace.shared.open(folder)
    }

    // MARK: Thumbnail

    private static func setThumbnailHidden(_ hidden: Bool) {
        let defaults = UserDefaults.standard
        let saved = defaults.string(forKey: DefaultsKey.systemCapturesThumbnailOriginal)
        if hidden {
            if saved == nil {
                let current = FinderPreferences.read(thumbnailKey, domain: captureDomain) as? Bool
                defaults.set(current.map { $0 ? "true" : "false" } ?? absent,
                             forKey: DefaultsKey.systemCapturesThumbnailOriginal)
            }
            if FinderPreferences.read(thumbnailKey, domain: captureDomain) as? Bool != false {
                FinderPreferences.write(false, key: thumbnailKey, domain: captureDomain)
            }
        } else if let saved {
            FinderPreferences.write(saved == absent ? nil : (saved == "true"),
                                    key: thumbnailKey, domain: captureDomain)
            defaults.removeObject(forKey: DefaultsKey.systemCapturesThumbnailOriginal)
        }
    }

    // MARK: Folder

    /// Where screencapture saves: its own `location`, or the Desktop.
    static func captureFolder() -> URL {
        let desktop = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Desktop")
        guard let raw = FinderPreferences.read(locationKey, domain: captureDomain) as? String,
              !raw.isEmpty else { return desktop }
        let url = URL(fileURLWithPath: (raw as NSString).expandingTildeInPath, isDirectory: true)
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory),
              isDirectory.boolValue else { return desktop }
        return url
    }

    private func watch(_ url: URL) {
        guard url != folder || source == nil else { return }
        stopWatching()
        let descriptor = open(url.path, O_EVTONLY)
        guard descriptor >= 0 else { return }
        folder = url
        let source = DispatchSource.makeFileSystemObjectSource(fileDescriptor: descriptor,
                                                               eventMask: [.write, .rename, .delete],
                                                               queue: queue)
        source.setEventHandler { [weak self, weak source] in
            guard let self, let source else { return }
            if source.data.isDisjoint(with: [.rename, .delete]) {
                self.scheduleScan()
            } else {
                DispatchQueue.main.async { self.followFolder(from: url) }
            }
        }
        source.setCancelHandler { close(descriptor) }
        queue.async { [weak self] in
            guard let self else { return }
            self.armedAt = Date()
            self.known = Set((try? FileManager.default.contentsOfDirectory(atPath: url.path)) ?? [])
        }
        self.source = source
        source.resume()
    }

    /// The watched folder was moved or deleted, and the descriptor follows the
    /// old one. macOS saves to the Desktop when the chosen folder is gone.
    private func followFolder(from url: URL) {
        guard folder == url else { return }
        stopWatching()
        syncWithPreferences()
    }

    private func stopWatching() {
        source?.cancel()
        source = nil
        folder = nil
        queue.async { [weak self] in
            self?.scanWork?.cancel()
            self?.scanWork = nil
            self?.known = []
        }
    }

    /// A save shows up as several writes; one scan after they settle.
    private func scheduleScan() {
        scanWork?.cancel()
        let work = DispatchWorkItem { [weak self] in self?.scan() }
        scanWork = work
        queue.asyncAfter(deadline: .now() + 0.35, execute: work)
    }

    private func scan() {
        guard let folder = DispatchQueue.main.sync(execute: { self.folder }) else { return }
        let names = (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []
        var newest: (url: URL, date: Date)?
        for name in names where !known.contains(name) && !name.hasPrefix(".") {
            known.insert(name)
            let url = folder.appendingPathComponent(name)
            guard Self.isScreenCapture(url) else { continue }
            let values = try? url.resourceValues(forKeys: [.creationDateKey, .isRegularFileKey, .isSymbolicLinkKey])
            guard values?.isRegularFile == true, values?.isSymbolicLink == false,
                  let created = values?.creationDate, created >= armedAt.addingTimeInterval(-2) else { continue }
            if newest == nil || created > newest!.date { newest = (url, created) }
        }
        // Only the capture the panel shows may leave the folder, because the
        // panel is the one way to keep it. ⌘⇧3 on two displays saves two files
        // at once, and the other one has to stay where macOS put it.
        let temporary = newest.flatMap { Self.temporaryFile(for: $0.url) }
        // Use the names that actually remain, so a subsequent capture can
        // immediately reuse the name of one just moved into temporary storage.
        known.formIntersection((try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? names)
        guard let capture = newest else { return }
        DispatchQueue.main.async { [weak self] in self?.present(temporary?.url ?? capture.url, temporary: temporary) }
    }

    /// App exports use the generic screenshot marker too. The extra native
    /// type keeps explicit saves and imported images outside this lifecycle.
    private static func temporaryFile(for url: URL) -> SystemCaptureTemporaryFile? {
        guard UserDefaults.standard.bool(forKey: DefaultsKey.systemCapturesTemporaryImages),
              UTType(filenameExtension: url.pathExtension)?.conforms(to: .image) == true,
              getxattr(url.path, nativeCaptureAttribute, nil, 0, 0, XATTR_NOFOLLOW) > 0 else { return nil }
        return try? SystemCaptureTemporaryFile(moving: url)
    }

    private static func isScreenCapture(_ url: URL) -> Bool {
        getxattr(url.path, captureAttribute, nil, 0, 0, 0) >= 0
    }

    static func saveCapture(from source: URL, to destination: URL) throws {
        guard destination.standardizedFileURL != source.standardizedFileURL else { return }
        let data = try Data(contentsOf: source, options: .mappedIfSafe)
        try data.write(to: destination, options: .atomic)
    }

    // MARK: Panel

    private func present(_ url: URL, temporary: SystemCaptureTemporaryFile?) {
        guard AppFeature.systemCaptures.isAvailable else { return }
        overlay?.close()
        let controller = SystemCaptureOverlayController(url: url, temporary: temporary, onExpand: { [weak self] expanded in
            guard let self, self.overlay === expanded else { return }
            self.overlay = nil
            self.expandedPreview?.close()
            self.expandedPreview = expanded
        }, onClose: { [weak self] closed in
            if self?.overlay === closed { self?.overlay = nil }
            if self?.expandedPreview === closed { self?.expandedPreview = nil }
        })
        overlay = controller
        controller.show()
    }
}

/// Owns a single captured image in a private directory until the preview and
/// any in-flight operation using its bytes have both released it.
final class SystemCaptureTemporaryFile {
    let originalURL: URL
    let url: URL

    func imageData() throws -> Data {
        try Data(contentsOf: url)
    }

    init(moving source: URL) throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("MacUtilsCapture-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false,
                                                attributes: [.posixPermissions: 0o700])
        let destination = directory.appendingPathComponent(source.lastPathComponent)
        do {
            try FileManager.default.moveItem(at: source, to: destination)
        } catch {
            try? FileManager.default.removeItem(at: directory)
            throw error
        }
        originalURL = source
        url = destination
    }

    deinit {
        try? FileManager.default.removeItem(at: url.deletingLastPathComponent())
    }
}

/// Reports a new save location, which the screenshot panel writes from its own
/// process. Without it, previews stopped after a change until the next sync.
private final class CaptureLocationObserver: NSObject {
    private let defaults: UserDefaults?
    private let key: String
    private let onChange: () -> Void

    init(domain: String, key: String, onChange: @escaping () -> Void) {
        defaults = UserDefaults(suiteName: domain)
        self.key = key
        self.onChange = onChange
        super.init()
        defaults?.addObserver(self, forKeyPath: key, options: [], context: nil)
    }

    deinit { defaults?.removeObserver(self, forKeyPath: key) }

    override func observeValue(forKeyPath keyPath: String?, of object: Any?,
                               change: [NSKeyValueChangeKey: Any]?,
                               context: UnsafeMutableRawPointer?) {
        DispatchQueue.main.async { [weak self] in self?.onChange() }
    }
}
