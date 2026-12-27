// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// The rules behind Free Up RAM, apart from the system calls so they can be
/// tested. Every number the feature shows is one it read: what an app held
/// before it quit less what is still held, never an estimate.
enum MemoryReliefSupport {
    struct ProcessSample: Equatable {
        let pid: pid_t
        let owner: pid_t
        let bytes: UInt64
    }

    struct Group: Equatable {
        var bytes: UInt64
        var members: [pid_t]
    }

    /// Below this an app is not worth quitting for its memory.
    static let minimumListedBytes: UInt64 = 50 * 1_048_576
    static let maximumListedApps = 12

    /// Each process under the app that answers for it.
    static func groups(_ samples: [ProcessSample]) -> [pid_t: Group] {
        var result: [pid_t: Group] = [:]
        for sample in samples {
            var group = result[sample.owner] ?? Group(bytes: 0, members: [])
            group.bytes = sum(group.bytes, sample.bytes)
            group.members.append(sample.pid)
            result[sample.owner] = group
        }
        return result
    }

    /// What came back: the memory the app held less what its processes that
    /// are still running hold now. A helper that grew cannot make it negative.
    static func returnedBytes(before: [pid_t: UInt64], stillHeld: [pid_t: UInt64]) -> UInt64 {
        let held = before.values.reduce(0, sum)
        let remaining = before.keys.compactMap { stillHeld[$0] }.reduce(0, sum)
        return held > remaining ? held - remaining : 0
    }

    private static func sum(_ lhs: UInt64, _ rhs: UInt64) -> UInt64 {
        let result = lhs.addingReportingOverflow(rhs)
        return result.overflow ? .max : result.partialValue
    }

    /// Finder, the Dock and the rest of the system's own interface live here.
    /// macOS needs them open, so they are listed without a way to quit them.
    static func canQuit(bundlePath: String?) -> Bool {
        guard let bundlePath else { return false }
        return !bundlePath.hasPrefix("/System/Library/")
    }

    // MARK: - Does the Mac need it?

    enum Need: Equatable {
        case enough, tight, critical
    }

    /// The kernel's own memory pressure level. A high "memory used" alone says
    /// nothing: macOS fills free RAM with files on purpose.
    static func need(kernelPressureLevel level: Int32) -> Need? {
        switch level {
        case 1: return .enough
        case 2: return .tight
        case 4: return .critical
        default: return nil
        }
    }

    // MARK: - Transparency test

    /// One reading of the process that draws the screen.
    struct DisplayReading: Equatable {
        let bytes: UInt64
        /// Of one processor core, as Activity Monitor counts it.
        let cpuPercent: Double
        let reducesTransparency: Bool
    }

    enum DisplayResult: Equatable {
        /// The setting did not change, so the two readings compare nothing.
        case sameSetting
        case better, noChange, worse
        /// One figure went down and the other went up.
        case mixed
    }

    /// Two readings a minute apart differ on their own. A change only counts
    /// past a tenth of the memory and at least 100 MB, or past a fifth of the
    /// processor use and at least two points.
    static func compare(before: DisplayReading, after: DisplayReading) -> DisplayResult {
        guard before.reducesTransparency != after.reducesTransparency else { return .sameSetting }
        let memory = change(from: Double(before.bytes), to: Double(after.bytes),
                            share: 0.1, minimum: 100 * 1_048_576)
        let processor = change(from: before.cpuPercent, to: after.cpuPercent, share: 0.2, minimum: 2)
        if memory == 0, processor == 0 { return .noChange }
        if memory <= 0, processor <= 0 { return .better }
        if memory >= 0, processor >= 0 { return .worse }
        return .mixed
    }

    private static func change(from before: Double, to after: Double, share: Double, minimum: Double) -> Int {
        let difference = after - before
        guard abs(difference) >= max(before * share, minimum) else { return 0 }
        return difference < 0 ? -1 : 1
    }

    static func cpuPercent(from first: UInt64, to last: UInt64, elapsed: TimeInterval) -> Double? {
        guard elapsed > 0, last >= first else { return nil }
        return Double(last - first) / (elapsed * 1_000_000_000) * 100
    }

    // MARK: - ps

    /// Lines look like "  437 WindowServer".
    static func windowServerPID(inProcessList output: String) -> pid_t? {
        for line in output.split(separator: "\n") {
            let columns = line.split(separator: " ", maxSplits: 1, omittingEmptySubsequences: true)
            guard columns.count == 2,
                  columns[1].trimmingCharacters(in: .whitespaces) == "WindowServer",
                  let pid = pid_t(columns[0]), pid > 0 else { continue }
            return pid
        }
        return nil
    }

    /// One line of `ps -o rss=,time=`, such as " 412304 193:07.52": resident
    /// memory in KiB, then processor time with minutes that never roll over
    /// into hours.
    static func processReading(_ output: String) -> (bytes: UInt64, cpuNanoseconds: UInt64)? {
        let columns = output.split(whereSeparator: \.isWhitespace)
        guard columns.count == 2, let kibibytes = UInt64(columns[0]), kibibytes > 0,
              kibibytes < UInt64.max / 1024 else { return nil }
        var seconds = 0.0
        for part in columns[1].split(separator: ":", omittingEmptySubsequences: false) {
            guard let value = Double(part.replacingOccurrences(of: ",", with: ".")),
                  value.isFinite, value >= 0 else { return nil }
            seconds = seconds * 60 + value
        }
        guard seconds < 1_000_000_000 else { return nil }
        return (kibibytes * 1024, UInt64((seconds * 1_000_000_000).rounded()))
    }
}
