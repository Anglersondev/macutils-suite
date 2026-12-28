// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import CoreGraphics
import Foundation

// The rules behind the optional tools added together: the window grid, modes,
// presentation mode, translate from screen, the floating window, the shortcut
// cheat sheet, the screen ruler and breaks. Pure on purpose, so the tests can
// check every decision without a screen, a window or a timer.

// MARK: - Window grid

enum WindowOverviewLayout {
    /// Tiles keep the shape of a typical window, whatever the window's own shape.
    static let tileAspect: CGFloat = 10.0 / 16.0
    static let spacing: CGFloat = 18
    static let headerHeight: CGFloat = 34
    static let labelHeight: CGFloat = 24
    static let maximumTileWidth: CGFloat = 380
    static let minimumTileWidth: CGFloat = 150

    static func columns(tileWidth: CGFloat, availableWidth: CGFloat) -> Int {
        guard tileWidth > 0 else { return 1 }
        return max(1, Int((availableWidth + spacing) / (tileWidth + spacing)))
    }

    /// The height every group needs at one tile width. Each group starts a
    /// new row and, when grouped, has its app's name above it.
    static func height(groupSizes: [Int], tileWidth: CGFloat, availableWidth: CGFloat,
                       showsHeaders: Bool) -> CGFloat {
        let columns = columns(tileWidth: tileWidth, availableWidth: availableWidth)
        let tileHeight = tileWidth * tileAspect + labelHeight
        var total: CGFloat = 0
        for count in groupSizes where count > 0 {
            let rows = (count + columns - 1) / columns
            total += (showsHeaders ? headerHeight : 0)
                + CGFloat(rows) * tileHeight
                + CGFloat(rows - 1) * spacing
                + spacing
        }
        return total
    }

    /// The widest equal tile that shows every window without scrolling. When
    /// even the smallest tile overflows, the smallest is used and the grid
    /// scrolls, so a tile never shrinks past being readable.
    static func tileWidth(groupSizes: [Int], in size: CGSize, showsHeaders: Bool) -> CGFloat {
        let counts = groupSizes.filter { $0 > 0 }
        guard !counts.isEmpty, size.width > 0, size.height > 0 else { return maximumTileWidth }
        var width = min(maximumTileWidth, size.width)
        while width > minimumTileWidth {
            if height(groupSizes: counts, tileWidth: width, availableWidth: size.width,
                      showsHeaders: showsHeaders) <= size.height {
                return width
            }
            width -= 10
        }
        return minimumTileWidth
    }

    /// Where the selection goes for an arrow key in a flat list laid out in
    /// rows of `columns`. Left and right walk the list; up and down jump a row
    /// and stay put at the edges.
    static func move(from index: Int, count: Int, columns: Int, dx: Int, dy: Int) -> Int {
        guard count > 0 else { return 0 }
        let current = min(max(index, 0), count - 1)
        if dx != 0 { return min(max(current + dx, 0), count - 1) }
        let next = current + dy * max(columns, 1)
        return next < 0 || next >= count ? current : next
    }

    /// The same for groups that each start a row of their own. Up and down go
    /// to the row on screen above or below, in the next group when this one
    /// ends, and to its last tile when that row is shorter.
    static func move(from index: Int, groupSizes: [Int], columns: Int, dx: Int, dy: Int) -> Int {
        let count = groupSizes.reduce(0, +)
        guard dx == 0, dy != 0, count > 0 else {
            return move(from: index, count: count, columns: columns, dx: dx, dy: dy)
        }
        let columns = max(columns, 1)
        let current = min(max(index, 0), count - 1)
        var rows: [Range<Int>] = []
        var start = 0
        for size in groupSizes where size > 0 {
            let end = start + size
            while start < end {
                let next = min(start + columns, end)
                rows.append(start..<next)
                start = next
            }
        }
        guard let row = rows.firstIndex(where: { $0.contains(current) }),
              rows.indices.contains(row + dy) else { return current }
        let target = rows[row + dy]
        return min(target.lowerBound + current - rows[row].lowerBound, target.upperBound - 1)
    }
}

// MARK: - Screen ruler

enum ScreenRulerUnit: String, CaseIterable {
    case points, pixels

    static func sanitized(_ raw: String?) -> ScreenRulerUnit {
        raw.flatMap(ScreenRulerUnit.init(rawValue:)) ?? .points
    }
}

enum ScreenRulerSupport {
    struct Measurement: Equatable {
        let width: Int
        let height: Int
        let distance: Int
    }

    /// Width, height and straight-line distance between two points, in the
    /// chosen unit: points as they are, pixels at the display's scale.
    static func measurement(from start: CGPoint, to end: CGPoint, scale: CGFloat) -> Measurement {
        let factor = max(scale, 1)
        let width = abs(end.x - start.x) * factor
        let height = abs(end.y - start.y) * factor
        return Measurement(width: Int(width.rounded()),
                           height: Int(height.rounded()),
                           distance: Int((width * width + height * height).squareRoot().rounded()))
    }

    static func label(_ measurement: Measurement) -> String {
        "\(measurement.width) × \(measurement.height)"
    }

    /// What ⌘C puts on the clipboard: the size, then the diagonal when the
    /// two differ.
    static func clipboardText(_ measurement: Measurement) -> String {
        guard measurement.width > 0, measurement.height > 0 else {
            return "\(max(measurement.width, measurement.height))"
        }
        return "\(measurement.width) × \(measurement.height) (\(measurement.distance))"
    }
}

// MARK: - Breaks

enum BreaksStyle: String, CaseIterable {
    case card, fullScreen

    static func sanitized(_ raw: String?) -> BreaksStyle {
        raw.flatMap(BreaksStyle.init(rawValue:)) ?? .card
    }
}

enum BreaksSupport {
    /// Minutes of use between reminders.
    static let intervals = [20, 30, 45, 50, 60, 90]
    /// Seconds a break lasts.
    static let lengths = [20, 60, 180, 300, 600]
    static let defaultInterval = 50
    static let defaultLength = 300
    /// How often the timer looks. Coarse on purpose: a reminder a few
    /// seconds late costs nothing, and the Mac sleeps between looks.
    static let tick: TimeInterval = 30
    static let snooze: TimeInterval = 5 * 60

    static func shouldTrackUse(remindersEnabled: Bool, remindersPaused: Bool,
                               pomodoroInProgress: Bool, noticeVisible: Bool) -> Bool {
        remindersEnabled && !remindersPaused && !pomodoroInProgress && !noticeVisible
    }

    static func sanitizedInterval(_ minutes: Int) -> Int {
        intervals.contains(minutes) ? minutes : defaultInterval
    }

    static func sanitizedLength(_ seconds: Int) -> Int {
        lengths.contains(seconds) ? seconds : defaultLength
    }

    /// Time away from the keyboard and mouse that already counts as a break:
    /// at least the break itself, and never less than two minutes, so reading
    /// a long page is not mistaken for stepping away.
    static func awayThreshold(length: Int) -> TimeInterval {
        TimeInterval(max(length, 120))
    }

    /// Seconds of use after one look of the timer. Being away long enough
    /// starts the count over; otherwise the time since the last look is added.
    static func advance(active: TimeInterval, elapsed: TimeInterval, idle: TimeInterval,
                        length: Int) -> TimeInterval {
        if idle >= awayThreshold(length: length) { return 0 }
        return max(0, active) + max(0, elapsed)
    }

    static func isDue(active: TimeInterval, intervalMinutes: Int) -> Bool {
        active >= TimeInterval(sanitizedInterval(intervalMinutes) * 60)
    }

    /// Whole minutes left, rounded up, so the panel never says 0 min before
    /// the reminder.
    static func minutesLeft(active: TimeInterval, intervalMinutes: Int) -> Int {
        let left = TimeInterval(sanitizedInterval(intervalMinutes) * 60) - active
        return max(1, Int((left / 60).rounded(.up)))
    }

    /// The countdown on the full-screen break, as m:ss.
    static func countdown(_ seconds: Int) -> String {
        let value = max(0, seconds)
        let rest = value % 60
        return "\(value / 60):" + (rest < 10 ? "0\(rest)" : "\(rest)")
    }
}

// MARK: - Modes

struct FocusModeProfile: Codable, Identifiable, Equatable {
    var id: UUID
    var name: String
    var symbol: String
    /// Bundle identifiers.
    var openApps: [String]
    var quitApps: [String]
    var hideOthers: Bool
    /// A saved window layout from the window organizer.
    var layoutID: UUID?
    /// Shortcuts app shortcuts to run, by name; empty runs nothing.
    var startShortcut: String
    var endShortcut: String

    init(id: UUID = UUID(), name: String, symbol: String, openApps: [String] = [],
         quitApps: [String] = [], hideOthers: Bool = false, layoutID: UUID? = nil,
         startShortcut: String = "", endShortcut: String = "") {
        self.id = id
        self.name = name
        self.symbol = symbol
        self.openApps = openApps
        self.quitApps = quitApps
        self.hideOthers = hideOthers
        self.layoutID = layoutID
        self.startShortcut = startShortcut
        self.endShortcut = endShortcut
    }

    /// Missing fields read as their empty value, so a mode saved by an older
    /// version, or edited by hand, still loads.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        name = try container.decodeIfPresent(String.self, forKey: .name) ?? ""
        symbol = try container.decodeIfPresent(String.self, forKey: .symbol) ?? FocusModesStore.symbols[0]
        openApps = try container.decodeIfPresent([String].self, forKey: .openApps) ?? []
        quitApps = try container.decodeIfPresent([String].self, forKey: .quitApps) ?? []
        hideOthers = try container.decodeIfPresent(Bool.self, forKey: .hideOthers) ?? false
        layoutID = try container.decodeIfPresent(UUID.self, forKey: .layoutID)
        startShortcut = try container.decodeIfPresent(String.self, forKey: .startShortcut) ?? ""
        endShortcut = try container.decodeIfPresent(String.self, forKey: .endShortcut) ?? ""
    }
}

enum FocusModesStore {
    static let maximumCount = 12
    static let symbols = ["briefcase.fill", "person.2.fill", "gamecontroller.fill", "book.fill",
                          "paintbrush.fill", "moon.fill", "music.note", "house.fill"]

    /// The three starting modes, written in the app's language the first
    /// time the list is read. They change nothing until edited, except the
    /// meeting and game modes, which hide the other apps.
    static func presets(work: String, meeting: String, game: String) -> [FocusModeProfile] {
        [FocusModeProfile(name: work, symbol: "briefcase.fill"),
         FocusModeProfile(name: meeting, symbol: "person.2.fill", hideOthers: true),
         FocusModeProfile(name: game, symbol: "gamecontroller.fill", hideOthers: true)]
    }

    /// Nil when nothing was ever saved, so the caller can offer the presets;
    /// an unreadable list reads as empty rather than bringing presets back
    /// over the person's own modes.
    static func load(from defaults: UserDefaults) -> [FocusModeProfile]? {
        guard let data = defaults.data(forKey: DefaultsKey.focusModesProfiles) else { return nil }
        let decoded = (try? JSONDecoder().decode([FocusModeProfile].self, from: data)) ?? []
        return Array(decoded.prefix(maximumCount))
    }

    static func store(_ profiles: [FocusModeProfile], in defaults: UserDefaults) {
        guard let data = try? JSONEncoder().encode(Array(profiles.prefix(maximumCount))) else { return }
        defaults.set(data, forKey: DefaultsKey.focusModesProfiles)
    }

    /// Bundle identifiers cleaned for storage: no blanks, no repeats, order kept.
    static func cleanedApps(_ apps: [String]) -> [String] {
        var seen = Set<String>()
        return apps.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && seen.insert($0).inserted }
    }

    /// Apps a mode hides: every regular app that is running, minus the ones
    /// the mode opens, the one in front and the app itself.
    static func appsToHide(running: [String], opening: [String], front: String?, own: String?) -> [String] {
        let kept = Set(opening + [front, own].compactMap { $0 })
        return running.filter { !kept.contains($0) }
    }
}

// MARK: - Translate from screen

enum ScreenTranslateSupport {
    /// Languages macOS translates on the device, by identifier.
    static let targetIdentifiers = ["en", "pt-BR", "es", "fr", "de", "it", "ja", "ko", "zh-Hans",
                                    "zh-Hant", "ru", "uk", "tr", "ar", "hi", "id", "nl", "pl", "th", "vi"]

    /// The translation that matches the app's own language. Slovak, Czech and
    /// Catalan have no on-device translation, so they fall back to English.
    static func target(forAppLanguage raw: String) -> String {
        switch raw {
        case "pt-BR": return "pt-BR"
        case "zh-Hans": return "zh-Hans"
        case "zh-TW", "zh-HK": return "zh-Hant"
        case "es", "fr", "de", "it", "ja", "ko", "nl", "ru", "uk", "tr": return raw
        default: return "en"
        }
    }

    static func resolvedTarget(saved: String?, appLanguage: String) -> String {
        if let saved, targetIdentifiers.contains(saved) { return saved }
        return target(forAppLanguage: appLanguage)
    }
}

// MARK: - Floating window

enum FloatingWindowSupport {
    static let frameRates = [10, 20, 30]
    static let defaultFrameRate = 20
    static let maximumWindows = 3
    static let minimumSide: CGFloat = 40

    static func sanitizedFrameRate(_ rate: Int) -> Int {
        frameRates.contains(rate) ? rate : defaultFrameRate
    }

    /// The part of a window a selection covers, in the window's own points
    /// from its top-left corner. Both rectangles use the window server's
    /// top-left screen coordinates. Nil when too little of the selection
    /// lands on the window to be worth showing.
    static func crop(selection: CGRect, windowFrame: CGRect) -> CGRect? {
        let overlap = selection.intersection(windowFrame)
        guard !overlap.isNull, overlap.width >= minimumSide, overlap.height >= minimumSide else { return nil }
        return CGRect(x: overlap.minX - windowFrame.minX,
                      y: overlap.minY - windowFrame.minY,
                      width: overlap.width,
                      height: overlap.height).integral
    }
}

// MARK: - Shortcut cheat sheet

enum ShortcutCheatsheetSupport {
    static let delays: [Double] = [0.6, 1.0, 1.6]
    static let defaultDelay = 1.0

    struct Row: Equatable {
        let title: String
        let keys: String
    }

    struct Section: Equatable {
        let title: String
        let rows: [Row]
    }

    struct Entry: Equatable {
        let menu: String
        let title: String
        let keys: String?
    }

    /// A key or click since Command went down means a shortcut in use. The
    /// hold's own monitors miss the ones another tap takes first, such as the
    /// Tab of the window switcher, so the system's own record decides.
    static func holdWasUndisturbed(for held: TimeInterval, sinceLastInput: TimeInterval) -> Bool {
        sinceLastInput > held
    }

    static func sanitizedDelay(_ delay: Double) -> Double {
        delays.contains(delay) ? delay : defaultDelay
    }

    // Layout of the sheet, in points.
    static let columnWidth: Double = 250
    static let columnSpacing: Double = 24
    static let padding: Double = 22
    static let headerHeight: Double = 44
    static let rowHeight: Double = 22
    static let sectionHeaderHeight: Double = 26
    static let sectionSpacing: Double = 14
    static let maximumColumns = 4

    static func columnCount(sectionCount: Int, availableWidth: Double) -> Int {
        guard sectionCount > 0 else { return 0 }
        let fitting = Int((availableWidth - 2 * padding + columnSpacing) / (columnWidth + columnSpacing))
        return max(1, min(maximumColumns, sectionCount, fitting))
    }

    static func height(of section: Section) -> Double {
        sectionHeaderHeight + Double(section.rows.count) * rowHeight + sectionSpacing
    }

    static func height(of column: [Section]) -> Double {
        column.reduce(0) { $0 + height(of: $1) }
    }

    /// Splits the sections into at most `count` columns of similar height,
    /// keeping menu bar order from the top of the first column down.
    static func columns(_ sections: [Section], count: Int) -> [[Section]] {
        guard !sections.isEmpty else { return [] }
        guard count > 1, sections.count > 1 else { return [sections] }
        let target = height(of: sections) / Double(count)
        var result: [[Section]] = [[]]
        var current = 0.0
        for section in sections {
            let weight = height(of: section)
            if let last = result.last, !last.isEmpty, result.count < count,
               current + weight / 2 > target {
                result.append([])
                current = 0
            }
            result[result.count - 1].append(section)
            current += weight
        }
        return result
    }

    /// The sheet's size for these columns, never taller than `maximumHeight`
    /// (the list scrolls past that).
    static func panelSize(columns: [[Section]], maximumHeight: Double) -> (width: Double, height: Double) {
        guard !columns.isEmpty else { return (380, headerHeight + 2 * padding + 70) }
        let count = Double(columns.count)
        let width = count * columnWidth + (count - 1) * columnSpacing + 2 * padding
        let content = columns.map { height(of: $0) }.max() ?? 0
        return (width, min(maximumHeight, headerHeight + content + 2 * padding))
    }

    /// One section per menu, in menu bar order, holding only the commands
    /// that have a shortcut. A command listed twice in one menu shows once.
    static func sections(from entries: [Entry]) -> [Section] {
        var order: [String] = []
        var rows: [String: [Row]] = [:]
        var seen: [String: Set<String>] = [:]
        for entry in entries {
            guard let keys = entry.keys, !keys.isEmpty, !entry.title.isEmpty else { continue }
            if rows[entry.menu] == nil {
                order.append(entry.menu)
                rows[entry.menu] = []
            }
            guard seen[entry.menu, default: []].insert(entry.title).inserted else { continue }
            rows[entry.menu]?.append(Row(title: entry.title, keys: keys))
        }
        return order.compactMap { menu in
            guard let list = rows[menu], !list.isEmpty else { return nil }
            return Section(title: menu, rows: list)
        }
    }
}
