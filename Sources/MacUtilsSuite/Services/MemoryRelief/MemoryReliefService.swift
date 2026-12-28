// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import Darwin

/// One app in the list, with its helper processes added in.
struct MemoryReliefApp: Identifiable {
    /// The instance the row was read from. A pid alone can be reused by
    /// another app between the reading and the click.
    let running: NSRunningApplication
    let pid: pid_t
    let name: String
    let bytes: UInt64
    let isBackground: Bool
    let canQuit: Bool
    let lastUsed: Date?

    var id: pid_t { pid }
}

/// Free Up RAM: which apps hold the most memory, an ordinary quit or restart,
/// and how much really came back. It also times the process that draws the
/// screen, so the effect of Reduce transparency is measured on this Mac
/// instead of promised.
///
/// Nothing here empties the file cache or touches a system service. Nothing
/// is sampled in the background either: lists are read while they are on
/// screen, and the only thing kept while installed is a note of when each app
/// was last in front. Main thread only.
final class MemoryReliefService: ObservableObject {
    static let shared = MemoryReliefService()
    private static var isLoaded = false

    struct Overview: Equatable {
        let used: UInt64
        let total: UInt64
        let compressed: UInt64
        let cached: UInt64
        let swapUsed: UInt64?
        let pressureLevel: Int32
    }

    enum Outcome: Equatable {
        case freed(name: String, bytes: UInt64)
        case restarted(name: String, before: UInt64, after: UInt64)
        case stillOpen(name: String)
    }

    @Published private(set) var apps: [MemoryReliefApp] = []
    @Published private(set) var overview: Overview?
    @Published private(set) var outcome: Outcome?
    /// Apps asked to close, or reopening, right now.
    @Published private(set) var busy: Set<pid_t> = []
    @Published private(set) var before: MemoryReliefSupport.DisplayReading?
    @Published private(set) var after: MemoryReliefSupport.DisplayReading?
    @Published private(set) var isMeasuringDisplay = false
    @Published private(set) var displayReadingFailed = false

    static let displayReadingSeconds: TimeInterval = 10
    /// A save dialog keeps an app open for as long as the person takes.
    private static let exitTimeout: TimeInterval = 60
    /// Long enough for an app to load its windows again.
    private static let reopenedReadingDelay: TimeInterval = 15

    private var isRefreshing = false
    private var lastUsed: [pid_t: Date] = [:]
    private var deactivationObserver: NSObjectProtocol?

    private init() {
        Self.isLoaded = true
    }

    /// Runs on install, uninstall and launch. An uninstall of a service that
    /// never came to life has nothing to tear down, so it stays unbuilt.
    static func syncWithPreferences() {
        guard AppFeature.memoryRelief.isAvailable || isLoaded else { return }
        shared.sync()
    }

    private func sync() {
        let center = NSWorkspace.shared.notificationCenter
        guard AppFeature.memoryRelief.isAvailable else {
            if let deactivationObserver { center.removeObserver(deactivationObserver) }
            deactivationObserver = nil
            lastUsed = [:]
            apps = []
            overview = nil
            outcome = nil
            resetDisplayTest()
            return
        }
        guard deactivationObserver == nil else { return }
        deactivationObserver = center.addObserver(
            forName: NSWorkspace.didDeactivateApplicationNotification, object: nil, queue: .main
        ) { [weak self] note in
            guard let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
                  app.processIdentifier > 0 else { return }
            self?.lastUsed[app.processIdentifier] = Date()
        }
    }

    // MARK: - Reading

    func refresh() {
        guard !isRefreshing, AppFeature.memoryRelief.isAvailable else { return }
        isRefreshing = true
        let ownPID = ProcessInfo.processInfo.processIdentifier
        let running = NSWorkspace.shared.runningApplications.filter {
            $0.processIdentifier > 0 && $0.processIdentifier != ownPID && !$0.isTerminated
                && $0.activationPolicy != .prohibited
        }
        let regular = Set(running.filter { $0.activationPolicy == .regular }.map(\.processIdentifier))
        let frontmost = NSWorkspace.shared.frontmostApplication?.processIdentifier
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let groups = MemoryReliefSupport.groups(Self.processSamples(regularApps: regular))
            let overview = Self.readOverview()
            DispatchQueue.main.async {
                guard let self else { return }
                self.isRefreshing = false
                guard AppFeature.memoryRelief.isAvailable else { return }
                let alive = Set(running.map(\.processIdentifier))
                self.lastUsed = self.lastUsed.filter { alive.contains($0.key) }
                self.overview = overview
                self.apps = running.compactMap { app -> MemoryReliefApp? in
                    let pid = app.processIdentifier
                    guard !app.isTerminated, let group = groups[pid],
                          group.bytes >= MemoryReliefSupport.minimumListedBytes else { return nil }
                    return MemoryReliefApp(
                        running: app,
                        pid: pid,
                        name: ResponsibleProcess.displayName(pid: pid, fallback: app.bundleIdentifier ?? ""),
                        bytes: group.bytes,
                        isBackground: app.activationPolicy != .regular,
                        canQuit: MemoryReliefSupport.canQuit(bundlePath: app.bundleURL?.path),
                        lastUsed: pid == frontmost ? nil : self.lastUsed[pid])
                }
                .sorted { $0.bytes == $1.bytes ? $0.pid < $1.pid : $0.bytes > $1.bytes }
                .prefix(MemoryReliefSupport.maximumListedApps)
                .map { $0 }
            }
        }
    }

    private static func readOverview() -> Overview? {
        guard let memory = SystemInfo.memoryUsage() else { return nil }
        var level: Int32 = 0
        var size = MemoryLayout<Int32>.size
        if sysctlbyname("kern.memorystatus_vm_pressure_level", &level, &size, nil, 0) != 0 { level = 0 }
        return Overview(used: memory.used, total: memory.total, compressed: memory.compressed,
                        cached: memory.cached, swapUsed: memory.swapUsed, pressureLevel: level)
    }

    /// Every process this user can read, under the app responsible for it. An
    /// app started from another one, such as an editor opened from Terminal,
    /// stays its own row: quitting the other would not close it.
    private static func processSamples(regularApps: Set<pid_t>) -> [MemoryReliefSupport.ProcessSample] {
        let estimatedCount = max(1, Int(proc_listallpids(nil, 0)))
        var pids = [pid_t](repeating: 0, count: estimatedCount + 32)
        let count = pids.withUnsafeMutableBytes { buffer in
            proc_listallpids(buffer.baseAddress, Int32(buffer.count))
        }
        guard count > 0 else { return [] }
        return pids.prefix(min(Int(count), pids.count)).compactMap { pid in
            guard pid > 0, let usage = resourceUsage(of: pid) else { return nil }
            let owner = regularApps.contains(pid) ? pid : ResponsibleProcess.owner(of: pid)
            return MemoryReliefSupport.ProcessSample(pid: pid, owner: owner, bytes: usage.ri_phys_footprint)
        }
    }

    /// The physical footprint is the figure in Activity Monitor's Memory column.
    private static func resourceUsage(of pid: pid_t) -> rusage_info_current? {
        var info = rusage_info_current()
        let status = withUnsafeMutablePointer(to: &info) { pointer in
            pointer.withMemoryRebound(to: rusage_info_t?.self, capacity: 1) { rebound in
                proc_pid_rusage(pid, RUSAGE_INFO_CURRENT, rebound)
            }
        }
        return status == 0 && info.ri_phys_footprint > 0 ? info : nil
    }

    // MARK: - Quit and restart

    private struct HeldProcess {
        let startedAt: UInt64
        let bytes: UInt64
    }

    func quit(_ app: MemoryReliefApp) { close(app, reopening: false) }

    func restart(_ app: MemoryReliefApp) { close(app, reopening: true) }

    /// The same request the app gets from its own Quit command, never a
    /// forced one: unsaved work is the app's to ask about.
    private func close(_ app: MemoryReliefApp, reopening: Bool) {
        guard app.canQuit, !busy.contains(app.pid) else { return }
        guard !app.running.isTerminated else {
            refresh()
            return
        }
        busy.insert(app.pid)
        outcome = nil
        let regular = Self.regularAppPIDs()
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let held = Self.heldProcesses(of: app.pid, regularApps: regular)
            DispatchQueue.main.async {
                guard let self else { return }
                guard app.running.terminate() || app.running.isTerminated else {
                    self.finish(app, .stillOpen(name: app.name))
                    return
                }
                self.waitForExit(of: app, held: held, reopening: reopening,
                                 deadline: Date(timeIntervalSinceNow: Self.exitTimeout))
            }
        }
    }

    private func waitForExit(of app: MemoryReliefApp, held: [pid_t: HeldProcess], reopening: Bool, deadline: Date) {
        guard app.running.isTerminated else {
            guard Date() < deadline else {
                finish(app, .stillOpen(name: app.name))
                return
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                self?.waitForExit(of: app, held: held, reopening: reopening, deadline: deadline)
            }
            return
        }
        // Helpers leave a moment after their app does.
        DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + 1.5) { [weak self] in
            let remaining = held.compactMap { pid, process -> (pid_t, UInt64)? in
                guard KillProcessService.startTime(for: pid) == process.startedAt,
                      let usage = Self.resourceUsage(of: pid) else { return nil }
                return (pid, usage.ri_phys_footprint)
            }
            let returned = MemoryReliefSupport.returnedBytes(
                before: held.mapValues(\.bytes),
                stillHeld: Dictionary(uniqueKeysWithValues: remaining))
            DispatchQueue.main.async {
                guard let self else { return }
                if reopening, let url = app.running.bundleURL {
                    let total = held.values.reduce(UInt64(0)) { $0 + $1.bytes }
                    self.reopen(app, at: url, before: total, returned: returned)
                } else {
                    self.finish(app, .freed(name: app.name, bytes: returned))
                }
            }
        }
    }

    private func reopen(_ app: MemoryReliefApp, at url: URL, before: UInt64, returned: UInt64) {
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = false
        NSWorkspace.shared.openApplication(at: url, configuration: configuration) { [weak self] opened, _ in
            DispatchQueue.main.async {
                guard let self else { return }
                guard let opened else {
                    self.finish(app, .freed(name: app.name, bytes: returned))
                    return
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + Self.reopenedReadingDelay) {
                    let regular = Self.regularAppPIDs()
                    DispatchQueue.global(qos: .userInitiated).async {
                        let held = Self.heldProcesses(of: opened.processIdentifier, regularApps: regular)
                        let after = held.values.reduce(UInt64(0)) { $0 + $1.bytes }
                        DispatchQueue.main.async {
                            self.finish(app, after > 0
                                ? .restarted(name: app.name, before: before, after: after)
                                : .freed(name: app.name, bytes: returned))
                        }
                    }
                }
            }
        }
    }

    private func finish(_ app: MemoryReliefApp, _ outcome: Outcome) {
        busy.remove(app.pid)
        guard AppFeature.memoryRelief.isAvailable else { return }
        self.outcome = outcome
        refresh()
    }

    private static func regularAppPIDs() -> Set<pid_t> {
        Set(NSWorkspace.shared.runningApplications
            .filter { $0.activationPolicy == .regular && $0.processIdentifier > 0 }
            .map(\.processIdentifier))
    }

    private static func heldProcesses(of owner: pid_t, regularApps: Set<pid_t>) -> [pid_t: HeldProcess] {
        var result: [pid_t: HeldProcess] = [:]
        for sample in processSamples(regularApps: regularApps) where sample.owner == owner {
            guard let startedAt = KillProcessService.startTime(for: sample.pid) else { continue }
            result[sample.pid] = HeldProcess(startedAt: startedAt, bytes: sample.bytes)
        }
        return result
    }

    // MARK: - Transparency test

    private struct DisplayCounter {
        let bytes: UInt64
        let cpuNanoseconds: UInt64
        let takenAt: TimeInterval
    }

    /// The first reading is the "before", every later one replaces the "after".
    func measureDisplay() {
        guard !isMeasuringDisplay, AppFeature.memoryRelief.isAvailable else { return }
        isMeasuringDisplay = true
        displayReadingFailed = false
        let reducesTransparency = NSWorkspace.shared.accessibilityDisplayShouldReduceTransparency
        let queue = DispatchQueue.global(qos: .userInitiated)
        queue.async { [weak self] in
            let pid = Self.windowServerPID()
            // Kept for both ends, so one reading never mixes two sources.
            let readsDirectly = pid.map { Self.resourceUsage(of: $0) != nil } ?? false
            let first = pid.flatMap { Self.displayCounter(of: $0, directly: readsDirectly) }
            queue.asyncAfter(deadline: .now() + (first == nil ? 0 : Self.displayReadingSeconds)) {
                let last = pid.flatMap { Self.displayCounter(of: $0, directly: readsDirectly) }
                let reading = Self.displayReading(from: first, to: last, reducesTransparency: reducesTransparency)
                DispatchQueue.main.async { self?.finishDisplayReading(reading) }
            }
        }
    }

    private static func displayReading(from first: DisplayCounter?, to last: DisplayCounter?,
                                       reducesTransparency: Bool) -> MemoryReliefSupport.DisplayReading? {
        guard let first, let last,
              let percent = MemoryReliefSupport.cpuPercent(from: first.cpuNanoseconds, to: last.cpuNanoseconds,
                                                           elapsed: last.takenAt - first.takenAt) else { return nil }
        return MemoryReliefSupport.DisplayReading(bytes: last.bytes, cpuPercent: percent,
                                                  reducesTransparency: reducesTransparency)
    }

    func resetDisplayTest() {
        before = nil
        after = nil
        displayReadingFailed = false
    }

    private func finishDisplayReading(_ reading: MemoryReliefSupport.DisplayReading?) {
        isMeasuringDisplay = false
        guard AppFeature.memoryRelief.isAvailable else { return }
        guard let reading else {
            displayReadingFailed = true
            return
        }
        if before == nil { before = reading } else { after = reading }
    }

    private static func windowServerPID() -> pid_t? {
        let listing = Shell.run("/bin/ps", ["-Aceo", "pid,comm"])
        guard listing.status == 0 else { return nil }
        return MemoryReliefSupport.windowServerPID(inProcessList: listing.output)
    }

    /// WindowServer belongs to another user. Where macOS keeps its usage from
    /// this one, `ps` still answers for memory and processor time.
    private static func displayCounter(of pid: pid_t, directly: Bool) -> DisplayCounter? {
        if directly {
            var timebase = mach_timebase_info_data_t()
            guard let usage = resourceUsage(of: pid), mach_timebase_info(&timebase) == KERN_SUCCESS else { return nil }
            let ticks = usage.ri_user_time.addingReportingOverflow(usage.ri_system_time)
            guard !ticks.overflow,
                  let nanoseconds = MetricFormat.machTimeNanoseconds(ticks.partialValue,
                                                                     numerator: timebase.numer,
                                                                     denominator: timebase.denom)
            else { return nil }
            return DisplayCounter(bytes: usage.ri_phys_footprint, cpuNanoseconds: nanoseconds,
                                  takenAt: ProcessInfo.processInfo.systemUptime)
        }
        let result = Shell.run("/bin/ps", ["-o", "rss=,time=", "-p", String(pid)])
        guard result.status == 0, let reading = MemoryReliefSupport.processReading(result.output) else { return nil }
        return DisplayCounter(bytes: reading.bytes, cpuNanoseconds: reading.cpuNanoseconds,
                              takenAt: ProcessInfo.processInfo.systemUptime)
    }
}
