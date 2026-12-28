// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// Names and rules for the settings copies kept in iCloud Drive. Pure logic:
/// the folder holds one current file for each Mac, plus a few dated copies.
enum SettingsCloudBackupSupport {
    static let keptCopies = 5

    /// The folder stands beside the user's own ones in iCloud Drive. The
    /// Developer build keeps its files apart.
    static func folder(in drive: URL, isDeveloperBuild: Bool) -> URL {
        drive.appendingPathComponent(isDeveloperBuild ? "MacUtils Suite Dev" : "MacUtils Suite",
                                     isDirectory: true)
    }

    static func driveURL(home: URL) -> URL {
        home.appendingPathComponent("Library/Mobile Documents/com~apple~CloudDocs", isDirectory: true)
    }

    /// The Mac's name, made safe as a file name.
    static func baseName(computerName: String?) -> String {
        let cleaned = (computerName ?? "")
            .components(separatedBy: CharacterSet(charactersIn: "/:\\").union(.controlCharacters).union(.newlines))
            .joined(separator: "-")
            .trimmingCharacters(in: CharacterSet(charactersIn: ". ").union(.whitespaces))
        return cleaned.isEmpty ? "Mac" : String(cleaned.prefix(80))
    }

    static func currentName(base: String) -> String { base + ".plist" }

    static func copyName(base: String, date: Date, timeZone: TimeZone = .current) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = timeZone
        formatter.dateFormat = "yyyy-MM-dd HH.mm.ss"
        return "\(base) \(formatter.string(from: date)).plist"
    }

    /// Whether the name is exactly a dated copy this Mac made. Another Mac's
    /// files and anything the user put in the folder never match.
    static func isCopy(_ name: String, base: String) -> Bool {
        guard name.hasPrefix(base + " "), name.hasSuffix(".plist") else { return false }
        let stamp = name.dropFirst(base.count + 1).dropLast(".plist".count)
        return stamp.range(of: #"^\d{4}-\d{2}-\d{2} \d{2}\.\d{2}\.\d{2}$"#, options: .regularExpression) != nil
    }

    /// The dated copies beyond the newest ones kept.
    static func copiesToRemove(from names: [String], base: String) -> [String] {
        Array(names.filter { isCopy($0, base: base) }.sorted(by: >).dropFirst(keptCopies))
    }

    /// The file about to be replaced is kept when it is from another day, so a
    /// wrong change does not take the good settings with it.
    static func keepsCopy(modified: Date, now: Date, calendar: Calendar = .current) -> Bool {
        !calendar.isDate(modified, inSameDayAs: now)
    }

    /// Some values hold JSON whose key order can differ between two exports.
    static func sameSettings(_ lhs: [String: Any], _ rhs: [String: Any]) -> Bool {
        lhs.count == rhs.count && lhs.allSatisfy { key, value in
            rhs[key].map { SettingsBackupSupport.matchesPortableValue(value, local: $0, key: key) } ?? false
        }
    }
}
