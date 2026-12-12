// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import CoreGraphics
import Foundation

/// The ways the organizer can arrange every window on one display at once.
enum WindowOrganizerArrangement: String, CaseIterable, Identifiable {
    case grid, columns, cascade

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .grid: return "square.grid.2x2"
        case .columns: return "rectangle.split.3x1"
        case .cascade: return "square.stack"
        }
    }

    /// Target frames, top-left coordinates like `area`, for `count` windows
    /// listed front to back. The front window gets the first cell of the grid
    /// and columns, and the last step of the cascade, so it stays on top with
    /// every title bar behind it still showing.
    func frames(count: Int, in area: CGRect, gap: CGFloat = 10) -> [CGRect] {
        guard count > 0, area.width > 0, area.height > 0 else { return [] }
        switch self {
        case .grid:
            let columns = Int(Double(count).squareRoot().rounded(.up))
            return Self.rows(count: count, columns: columns, in: area, gap: gap)
        case .columns:
            // As many full-height columns as stay readable, then a second row.
            let fit = max(1, Int((area.width + gap) / (Self.minimumColumnWidth + gap)))
            return Self.rows(count: count, columns: min(count, fit), in: area, gap: gap)
        case .cascade:
            let size = CGSize(width: (area.width * 0.62).rounded(), height: (area.height * 0.72).rounded())
            let step: CGFloat = 30
            let room = min(area.width - size.width, area.height - size.height) - 2 * gap
            let steps = max(1, Int(room / step) + 1)
            return (0..<count).map { index in
                // Back windows take the first steps; the front one lands last.
                let position = CGFloat((count - 1 - index) % steps)
                return CGRect(x: area.minX + gap + position * step,
                              y: area.minY + gap + position * step,
                              width: size.width, height: size.height)
            }
        }
    }

    static let minimumColumnWidth: CGFloat = 420

    /// Fills rows of `columns` cells; a short last row shares its width.
    private static func rows(count: Int, columns: Int, in area: CGRect, gap: CGFloat) -> [CGRect] {
        let columns = max(1, min(columns, count))
        let rowCount = (count + columns - 1) / columns
        let height = ((area.height - gap * CGFloat(rowCount + 1)) / CGFloat(rowCount)).rounded(.down)
        var frames: [CGRect] = []
        frames.reserveCapacity(count)
        for row in 0..<rowCount {
            let inRow = row == rowCount - 1 ? count - columns * (rowCount - 1) : columns
            let width = ((area.width - gap * CGFloat(inRow + 1)) / CGFloat(inRow)).rounded(.down)
            for column in 0..<inRow {
                frames.append(CGRect(x: area.minX + gap + CGFloat(column) * (width + gap),
                                     y: area.minY + gap + CGFloat(row) * (height + gap),
                                     width: width, height: height))
            }
        }
        return frames
    }
}

/// Where each window was when the person saved the layout. Frames are in
/// window-server coordinates (top-left origin), the same as the window list.
struct SavedWindowLayout: Codable, Identifiable, Equatable {
    struct Window: Codable, Equatable {
        let bundleID: String
        let title: String
        let frame: CGRect
    }

    let id: UUID
    var name: String
    let windows: [Window]
}

/// A window on screen now, reduced to what a saved layout can match on.
struct WindowOrganizerCandidate: Equatable {
    let bundleID: String
    let title: String
}

enum WindowOrganizerLayouts {
    static let maximumCount = 12

    static func load(from defaults: UserDefaults = .standard) -> [SavedWindowLayout] {
        guard let data = defaults.data(forKey: DefaultsKey.windowOrganizerLayouts),
              let layouts = try? JSONDecoder().decode([SavedWindowLayout].self, from: data)
        else { return [] }
        return Array(layouts.prefix(maximumCount))
    }

    static func store(_ layouts: [SavedWindowLayout], in defaults: UserDefaults = .standard) {
        let kept = Array(layouts.prefix(maximumCount))
        guard !kept.isEmpty, let data = try? JSONEncoder().encode(kept) else {
            defaults.removeObject(forKey: DefaultsKey.windowOrganizerLayouts)
            return
        }
        defaults.set(data, forKey: DefaultsKey.windowOrganizerLayouts)
    }

    /// The first "Layout N" name not already taken.
    static func nextDefaultName(format: String, existing: [SavedWindowLayout]) -> String {
        let names = Set(existing.map(\.name))
        var number = existing.count + 1
        while names.contains(String(format: format, number)) { number += 1 }
        return String(format: format, number)
    }

    /// Pairs saved windows with windows open now: first the same app with the
    /// same title, then the same app in the order the windows were saved. Each
    /// open window is used once. Returns (saved index, candidate index) pairs.
    static func match(_ saved: [SavedWindowLayout.Window],
                      to candidates: [WindowOrganizerCandidate]) -> [(saved: Int, candidate: Int)] {
        var used = Set<Int>()
        var pairs: [Int: Int] = [:]
        for (savedIndex, window) in saved.enumerated() where !window.title.isEmpty {
            if let index = candidates.indices.first(where: {
                !used.contains($0) && candidates[$0].bundleID == window.bundleID
                    && candidates[$0].title == window.title
            }) {
                used.insert(index)
                pairs[savedIndex] = index
            }
        }
        for (savedIndex, window) in saved.enumerated() where pairs[savedIndex] == nil {
            if let index = candidates.indices.first(where: {
                !used.contains($0) && candidates[$0].bundleID == window.bundleID
            }) {
                used.insert(index)
                pairs[savedIndex] = index
            }
        }
        return pairs.sorted { $0.key < $1.key }.map { (saved: $0.key, candidate: $0.value) }
    }
}
