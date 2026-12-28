// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// The settings copies kept in iCloud Drive: names, which files the app may
/// remove, and when a write is worth making.
enum SettingsCloudBackupTests {
    static func run(_ suite: TestSuite) {
        typealias Support = SettingsCloudBackupSupport
        let utc = TimeZone(identifier: "UTC")!
        let noon = Date(timeIntervalSince1970: 1_798_459_200)

        suite.expect(Support.baseName(computerName: "Ana/Work: Mac") == "Ana-Work- Mac"
                        && Support.baseName(computerName: "../..") == "-"
                        && Support.baseName(computerName: " . ") == "Mac"
                        && Support.baseName(computerName: nil) == "Mac",
                     "a Mac's name can never leave the backup folder or be empty")
        let copy = Support.copyName(base: "Mac", date: noon, timeZone: utc)
        suite.expect(copy == "Mac 2026-12-28 12.00.00.plist" && Support.isCopy(copy, base: "Mac"),
                     "a kept copy carries the date it was made")

        let mine = (1...7).map { "Mac 2026-12-0\($0) 10.00.00.plist" }
        let others = ["Mac.plist", "Mac Pro.plist", "Mac Pro 2026-01-01 10.00.00.plist", "Mac notes.plist",
                      "Mac 2026-01-01.plist", "Mac 2026-01-01 10.00.00.txt", "Photos"]
        suite.expect(Support.copiesToRemove(from: (mine + others).shuffled(), base: "Mac")
                        == [mine[1], mine[0]],
                     "only this Mac's oldest dated copies are removed, never another file")
        suite.expect(Support.copiesToRemove(from: Array(mine.prefix(5)) + others, base: "Mac").isEmpty,
                     "nothing is removed while the copies fit")

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = utc
        suite.expect(!Support.keepsCopy(modified: noon, now: noon.addingTimeInterval(3_600), calendar: calendar)
                        && Support.keepsCopy(modified: noon, now: noon.addingTimeInterval(86_400), calendar: calendar),
                     "the file being replaced is kept once a day")

        let style = DefaultsKey.screenshotWatermarkStyle
        suite.expect(Support.sameSettings(["a": 1, "b": "x"], ["b": "x", "a": 1])
                        && !Support.sameSettings(["a": 1], ["a": 2])
                        && !Support.sameSettings(["a": 1], ["a": 1, "b": 1])
                        && !Support.sameSettings(["a": 1, "b": 1], ["a": 1]),
                     "a write happens only when a setting changed")
        suite.expect(!Support.sameSettings([style: "{}"], [:]), "a setting that went away counts as a change")

        suite.expect(DefaultsKey.settingsCloudBackupEnabled == "settingsCloudBackupEnabled"
                        && Defaults.registeredDefaults[DefaultsKey.settingsCloudBackupEnabled] as? Bool == false,
                     "nothing goes to iCloud Drive until the person turns it on")
        suite.expect(SettingsBackupSupport.exportKeys().contains(DefaultsKey.settingsCloudBackupEnabled),
                     "restoring from iCloud brings automatic backup back on")
        let home = URL(fileURLWithPath: "/Users/fixture", isDirectory: true)
        let drive = Support.driveURL(home: home)
        suite.expect(Support.folder(in: drive, isDeveloperBuild: false).path
                        == "/Users/fixture/Library/Mobile Documents/com~apple~CloudDocs/MacUtils Suite"
                        && Support.folder(in: drive, isDeveloperBuild: true)
                        != Support.folder(in: drive, isDeveloperBuild: false),
                     "the files sit in a folder of their own in iCloud Drive")
    }
}
