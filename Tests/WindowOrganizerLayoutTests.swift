// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import CoreGraphics
import Foundation

enum WindowOrganizerLayoutTests {
    static func run(_ suite: TestSuite) {
        arrangements(suite)
        matching(suite)
        storage(suite)
    }

    private static func arrangements(_ suite: TestSuite) {
        let area = CGRect(x: 0, y: 25, width: 1500, height: 900)
        for arrangement in WindowOrganizerArrangement.allCases {
            suite.expect(arrangement.frames(count: 0, in: area).isEmpty,
                         "\(arrangement) places nothing without windows")
            for count in 1...9 {
                let frames = arrangement.frames(count: count, in: area)
                suite.expect(frames.count == count, "\(arrangement) gives every one of \(count) windows a place")
                suite.expect(frames.allSatisfy { area.contains($0) },
                             "\(arrangement) keeps \(count) windows inside the work area")
                if arrangement != .cascade {
                    let overlaps = frames.indices.contains { a in
                        frames.indices.contains { b in a < b && frames[a].intersects(frames[b]) }
                    }
                    suite.expect(!overlaps, "\(arrangement) never stacks \(count) windows on each other")
                }
            }
        }
        let three = WindowOrganizerArrangement.grid.frames(count: 3, in: area)
        suite.expect(three[0].minY == three[1].minY && three[2].minY > three[0].minY,
                     "a grid of three fills one row of two, then one")
        suite.expect(three[2].width > three[0].width, "a short last row shares the width")
        let pair = WindowOrganizerArrangement.columns.frames(count: 2, in: area)
        suite.expect(pair[0].height == pair[1].height && pair[0].height > 850,
                     "two windows side by side take the full height")
        let cascade = WindowOrganizerArrangement.cascade.frames(count: 4, in: area)
        suite.expect(cascade[0].minX > cascade[3].minX && cascade[0].minY > cascade[3].minY,
                     "the front window lands on the last step of the cascade")
    }

    private static func matching(_ suite: TestSuite) {
        let saved = [
            SavedWindowLayout.Window(bundleID: "com.apple.Safari", title: "Docs", frame: CGRect(x: 0, y: 0, width: 800, height: 600)),
            SavedWindowLayout.Window(bundleID: "com.apple.Safari", title: "Mail", frame: CGRect(x: 800, y: 0, width: 700, height: 600)),
            SavedWindowLayout.Window(bundleID: "com.apple.Notes", title: "", frame: CGRect(x: 0, y: 600, width: 500, height: 300)),
            SavedWindowLayout.Window(bundleID: "com.apple.Music", title: "Music", frame: CGRect(x: 500, y: 600, width: 500, height: 300)),
        ]
        let open = [
            WindowOrganizerCandidate(bundleID: "com.apple.Safari", title: "Other"),
            WindowOrganizerCandidate(bundleID: "com.apple.Safari", title: "Docs"),
            WindowOrganizerCandidate(bundleID: "com.apple.Notes", title: "Shopping"),
            WindowOrganizerCandidate(bundleID: "", title: "Music"),
        ]
        let pairs = WindowOrganizerLayouts.match(saved, to: open)
        suite.expect(pairs.map(\.saved) == [0, 1, 2] && pairs.map(\.candidate) == [1, 0, 2],
                     "a layout matches the same title first, then the same app, each window once")
        suite.expect(WindowOrganizerLayouts.match(saved, to: []).isEmpty,
                     "a layout with no open windows moves nothing")
    }

    private static func storage(_ suite: TestSuite) {
        let suiteName = "dev.anglerson.macutilssuite.tests.WindowOrganizerLayout"
        guard let defaults = UserDefaults(suiteName: suiteName) else {
            suite.expect(false, "a scratch defaults domain opens")
            return
        }
        defaults.removePersistentDomain(forName: suiteName)
        defer { defaults.removePersistentDomain(forName: suiteName) }
        suite.expect(WindowOrganizerLayouts.load(from: defaults).isEmpty, "no layouts until one is saved")
        let layout = SavedWindowLayout(id: UUID(), name: "Work", windows: [
            .init(bundleID: "com.apple.Safari", title: "Docs", frame: CGRect(x: 10, y: 40, width: 900, height: 700)),
        ])
        WindowOrganizerLayouts.store([layout], in: defaults)
        suite.expect(WindowOrganizerLayouts.load(from: defaults) == [layout], "a saved layout reads back unchanged")
        let many = (0..<20).map { SavedWindowLayout(id: UUID(), name: "L\($0)", windows: layout.windows) }
        WindowOrganizerLayouts.store(many, in: defaults)
        suite.expect(WindowOrganizerLayouts.load(from: defaults).count == WindowOrganizerLayouts.maximumCount,
                     "saved layouts stay within the limit")
        WindowOrganizerLayouts.store([], in: defaults)
        suite.expect(defaults.object(forKey: DefaultsKey.windowOrganizerLayouts) == nil,
                     "deleting the last layout leaves nothing behind")
        suite.expect(WindowOrganizerLayouts.nextDefaultName(format: "Layout %d", existing: [layout]) == "Layout 2",
                     "a new layout gets the next free number")
        suite.expect(!SettingsBackupSupport.exportKeys().contains(DefaultsKey.windowOrganizerLayouts),
                     "window places stay on this Mac and out of settings backups")
    }
}
