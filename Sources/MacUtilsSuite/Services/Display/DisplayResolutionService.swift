// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import Combine
import CoreGraphics

/// One resolution a display can show, as the user picks it.
struct DisplayModeOption: Identifiable, Hashable {
    let id: String
    /// Size in points: what the desktop looks like.
    let width: Int
    let height: Int
    let pixelWidth: Int
    let pixelHeight: Int
    let refreshRate: Int
    var isHiDPI: Bool { pixelWidth > width }
}

/// A connected display with the resolutions it offers.
struct DisplayResolutionEntry: Identifiable {
    let id: CGDirectDisplayID
    let name: String
    let options: [DisplayModeOption]
    let currentID: String?
    /// The display has HiDPI modes, so a plain one there is low resolution.
    let supportsHiDPI: Bool
}

/// Screen resolution. Lists every mode CoreGraphics offers, the HiDPI and
/// low resolution duplicates System Settings hides included, and switches
/// with a trial: the new mode holds for the session only, and goes back on
/// its own unless the user keeps it, so a mode the monitor cannot show
/// never strands a black screen. Nothing runs while Settings is closed.
final class DisplayResolutionService: ObservableObject {
    static let shared = DisplayResolutionService()
    static let trialSeconds = 15

    @Published private(set) var displays: [DisplayResolutionEntry] = []
    /// The display on trial and when it goes back on its own.
    @Published private(set) var trial: (display: CGDirectDisplayID, deadline: Date)?

    private var modes: [CGDirectDisplayID: [String: CGDisplayMode]] = [:]
    private var trialMode: CGDisplayMode?
    private var previousMode: CGDisplayMode?
    private var revertWork: DispatchWorkItem?
    private var quitObserver: NSObjectProtocol?

    private init() {}

    func refresh(showAll: Bool) {
        var entries: [DisplayResolutionEntry] = []
        var objects: [CGDirectDisplayID: [String: CGDisplayMode]] = [:]
        for screen in NSScreen.screens {
            let key = NSDeviceDescriptionKey("NSScreenNumber")
            guard let number = screen.deviceDescription[key] as? NSNumber else { continue }
            let display = CGDirectDisplayID(number.uint32Value)
            let (options, byID, supportsHiDPI) = Self.options(for: display, showAll: showAll)
            let current = CGDisplayCopyDisplayMode(display).map(Self.option(for:))
            // The current mode is always listed, even when the filter hides it.
            var listed = options
            if let current, !listed.contains(where: { $0.id == current.id }) {
                listed.append(current)
                listed.sort(by: Self.isLarger)
            }
            var table = byID
            if let current, table[current.id] == nil, let mode = CGDisplayCopyDisplayMode(display) {
                table[current.id] = mode
            }
            objects[display] = table
            entries.append(DisplayResolutionEntry(id: display, name: screen.localizedName, options: listed,
                                                  currentID: current?.id, supportsHiDPI: supportsHiDPI))
        }
        modes = objects
        displays = entries
    }

    /// Switches for this session only and starts the countdown back.
    func tryOption(_ option: DisplayModeOption, on display: CGDirectDisplayID, showAll: Bool) {
        guard trial == nil, let mode = modes[display]?[option.id],
              let current = CGDisplayCopyDisplayMode(display),
              Self.option(for: current).id != option.id else { return }
        guard Self.configure(display, mode: mode, option: .forSession) else { return }
        previousMode = current
        trialMode = mode
        trial = (display, Date().addingTimeInterval(TimeInterval(Self.trialSeconds)))
        let work = DispatchWorkItem { [weak self] in self?.revert(showAll: showAll) }
        revertWork = work
        // The countdown dies with the app, so quitting ends the trial too.
        quitObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.willTerminateNotification, object: nil, queue: .main
        ) { [weak self] _ in self?.revert(showAll: showAll) }
        DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(Self.trialSeconds), execute: work)
        refresh(showAll: showAll)
    }

    /// Keeps the trial mode across restarts.
    func keep(showAll: Bool) {
        guard let trial, let trialMode else { return }
        _ = Self.configure(trial.display, mode: trialMode, option: .permanently)
        finishTrial()
        refresh(showAll: showAll)
    }

    /// Puts back the mode from before the trial.
    func revert(showAll: Bool) {
        guard let trial, let previousMode else { return }
        _ = Self.configure(trial.display, mode: previousMode, option: .forSession)
        finishTrial()
        refresh(showAll: showAll)
    }

    private func finishTrial() {
        revertWork?.cancel()
        revertWork = nil
        if let quitObserver { NotificationCenter.default.removeObserver(quitObserver) }
        quitObserver = nil
        trial = nil
        trialMode = nil
        previousMode = nil
    }

    // MARK: CoreGraphics

    private static func configure(_ display: CGDirectDisplayID, mode: CGDisplayMode,
                                  option: CGConfigureOption) -> Bool {
        var config: CGDisplayConfigRef?
        guard CGBeginDisplayConfiguration(&config) == .success, let config else { return false }
        guard CGConfigureDisplayWithDisplayMode(config, display, mode, nil) == .success else {
            _ = CGCancelDisplayConfiguration(config)
            return false
        }
        return CGCompleteDisplayConfiguration(config, option) == .success
    }

    private static func options(for display: CGDirectDisplayID, showAll: Bool)
        -> ([DisplayModeOption], [String: CGDisplayMode], Bool) {
        let query = [kCGDisplayShowDuplicateLowResolutionModes: kCFBooleanTrue] as CFDictionary
        let all = (CGDisplayCopyAllDisplayModes(display, query) as? [CGDisplayMode] ?? [])
            .filter { $0.isUsableForDesktopGUI() }
        let supportsHiDPI = all.contains { $0.pixelWidth > $0.width }
        let currentRate = CGDisplayCopyDisplayMode(display).map { Int($0.refreshRate.rounded()) } ?? 0
        // One entry per size and kind: the current refresh rate first, then
        // the fastest. "Show every resolution" also keeps each rate.
        var best: [String: (DisplayModeOption, CGDisplayMode)] = [:]
        for mode in all {
            let option = option(for: mode)
            if !showAll, supportsHiDPI, !option.isHiDPI { continue }
            let key = showAll ? option.id : "\(option.width)x\(option.height)-\(option.isHiDPI)"
            if let held = best[key]?.0 {
                let heldScore = (held.refreshRate == currentRate ? 1 : 0, held.refreshRate, held.pixelWidth)
                let score = (option.refreshRate == currentRate ? 1 : 0, option.refreshRate, option.pixelWidth)
                guard score > heldScore else { continue }
            }
            best[key] = (option, mode)
        }
        let options = best.values.map(\.0).sorted(by: isLarger)
        var byID: [String: CGDisplayMode] = [:]
        for (option, mode) in best.values { byID[option.id] = mode }
        return (options, byID, supportsHiDPI)
    }

    private static func option(for mode: CGDisplayMode) -> DisplayModeOption {
        let rate = Int(mode.refreshRate.rounded())
        return DisplayModeOption(id: "\(mode.width)x\(mode.height)@\(mode.pixelWidth)x\(mode.pixelHeight)r\(rate)",
                                 width: mode.width, height: mode.height,
                                 pixelWidth: mode.pixelWidth, pixelHeight: mode.pixelHeight,
                                 refreshRate: rate)
    }

    private static func isLarger(_ lhs: DisplayModeOption, _ rhs: DisplayModeOption) -> Bool {
        if lhs.width != rhs.width { return lhs.width > rhs.width }
        if lhs.height != rhs.height { return lhs.height > rhs.height }
        if lhs.isHiDPI != rhs.isHiDPI { return lhs.isHiDPI }
        return lhs.refreshRate > rhs.refreshRate
    }
}
