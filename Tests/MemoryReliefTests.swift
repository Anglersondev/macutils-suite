// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// Free Up RAM only reports what it read, so the arithmetic, the parsing and
/// the thresholds are pinned down here.
enum MemoryReliefTests {
    typealias Support = MemoryReliefSupport

    static func run(_ suite: TestSuite) {
        catalog(suite)
        strings(suite)
        grouping(suite)
        transparencyTest(suite)
        processList(suite)
        realReading(suite)
    }

    private static func catalog(_ suite: TestSuite) {
        suite.expect(!AppFeature.memoryRelief.installedByDefault && AppFeature.memoryRelief.permissions.isEmpty,
                     "Free Up RAM is an optional install and needs no permission")
        suite.expect(AppFeature.memoryRelief.energyProfile == .idle,
                     "Free Up RAM does nothing while it is not on screen")
        suite.expect(AppFeature.memoryRelief.settingsDestination.page == .memoryRelief
                        && FeatureVisibilitySupport.features(for: .memoryRelief) == [.memoryRelief],
                     "Free Up RAM opens its own Settings page, which leaves with it")
        suite.expect(Defaults.registeredDefaults[DefaultsKey.panelUtilityMemoryRelief] as? Bool == true,
                     "the panel row ships visible like its siblings and travels in backups")
    }

    private static func strings(_ suite: TestSuite) {
        for language in AppLanguage.allCases {
            let text = MemoryReliefStrings.localized(language)
            suite.expect(String(format: text.freedFormat, "Mail", "1.2 GB").contains("1.2 GB")
                            && String(format: text.stillOpenFormat, "Mail").contains("Mail")
                            && String(format: text.lastUsedFormat, "now").contains("now"),
                         "Free Up RAM fills in its messages in \(language.rawValue)")
            let restarted = String(format: text.restartedFormat, "Mail", "3 GB", "1 GB")
            suite.expect(["Mail", "3 GB", "1 GB"].allSatisfy { restarted.contains($0) },
                         "a restart names the app and both readings in \(language.rawValue)")
        }
    }

    private static func grouping(_ suite: TestSuite) {
        let groups = Support.groups([
            .init(pid: 10, owner: 10, bytes: 100), .init(pid: 11, owner: 10, bytes: 250),
            .init(pid: 20, owner: 20, bytes: 40),
        ])
        suite.expect(groups[10] == Support.Group(bytes: 350, members: [10, 11]) && groups[20]?.bytes == 40,
                     "helpers count under the app responsible for them")

        suite.expect(Support.returnedBytes(before: [10: 100, 11: 250], stillHeld: [:]) == 350,
                     "an app that left with its helpers gives back everything it held")
        suite.expect(Support.returnedBytes(before: [10: 100, 11: 250], stillHeld: [11: 200, 99: 5_000]) == 150,
                     "a helper still running is not counted as freed, and a stranger is ignored")
        suite.expect(Support.returnedBytes(before: [10: 100], stillHeld: [10: 900]) == 0,
                     "a process that grew never reads as memory freed")

        suite.expect(!Support.canQuit(bundlePath: "/System/Library/CoreServices/Finder.app")
                        && !Support.canQuit(bundlePath: nil),
                     "macOS's own interface is never offered for quitting")
        suite.expect(Support.canQuit(bundlePath: "/Applications/Slack.app")
                        && Support.canQuit(bundlePath: "/System/Applications/Mail.app"),
                     "apps can be quit, Apple's own included")

        suite.expect(Support.need(kernelPressureLevel: 1) == .enough && Support.need(kernelPressureLevel: 2) == .tight
                        && Support.need(kernelPressureLevel: 4) == .critical
                        && Support.need(kernelPressureLevel: 0) == nil,
                     "advice follows the kernel's pressure level and stays silent without one")
    }

    private static func transparencyTest(_ suite: TestSuite) {
        let megabyte: UInt64 = 1_048_576
        func reading(_ megabytes: UInt64, _ cpu: Double, _ reduces: Bool) -> Support.DisplayReading {
            .init(bytes: megabytes * megabyte, cpuPercent: cpu, reducesTransparency: reduces)
        }
        let before = reading(1_500, 20, false)
        suite.expect(Support.compare(before: before, after: reading(700, 8, false)) == .sameSetting,
                     "a drop with the same setting is not credited to transparency")
        suite.expect(Support.compare(before: before, after: reading(1_450, 21, true)) == .noChange,
                     "ordinary variation is not a difference")
        suite.expect(Support.compare(before: before, after: reading(1_480, 10, true)) == .better
                        && Support.compare(before: before, after: reading(1_100, 20, true)) == .better,
                     "either figure falling clearly counts as better")
        suite.expect(Support.compare(before: before, after: reading(1_900, 20, true)) == .worse,
                     "a rise is reported as one")
        suite.expect(Support.compare(before: before, after: reading(1_100, 40, true)) == .mixed,
                     "one down and one up is not called an improvement")
        suite.expect(Support.compare(before: reading(200, 1, true), after: reading(150, 0.2, false)) == .noChange,
                     "small figures do not turn into big percentages")

        suite.expectClose(Support.cpuPercent(from: 1_000_000_000, to: 3_000_000_000, elapsed: 10) ?? -1, 20,
                          "two seconds of processor in ten is 20% of a core")
        suite.expect(Support.cpuPercent(from: 5, to: 4, elapsed: 10) == nil
                        && Support.cpuPercent(from: 4, to: 5, elapsed: 0) == nil,
                     "a counter that went back or no time at all gives no figure")
    }

    private static func processList(_ suite: TestSuite) {
        let list = "  PID COMM\n    1 launchd\n  188 WindowServerHelper\n  391 WindowServer\n"
        suite.expect(Support.windowServerPID(inProcessList: list) == 391,
                     "the process that draws the screen is found by its exact name")
        suite.expect(Support.windowServerPID(inProcessList: "  PID COMM\n") == nil, "no such process gives no reading")

        let reading = Support.processReading(" 412304 193:07.52\n")
        suite.expect(reading?.bytes == 412_304 * 1024 && reading?.cpuNanoseconds == 11_587_520_000_000,
                     "ps memory is KiB and its minutes run past the hour")
        suite.expect(Support.processReading("412304 0:01,50")?.cpuNanoseconds == 1_500_000_000,
                     "a decimal comma reads the same")
        for broken in ["", "412304", "0 0:01.00", "x 0:01.00", "412304 a:b", "412304 1:-2"] {
            suite.expect(Support.processReading(broken) == nil, "'\(broken)' is not a reading")
        }
    }

    /// The commands the service runs, against the ps of the Mac under test.
    private static func realReading(_ suite: TestSuite) {
        let own = ProcessInfo.processInfo.processIdentifier
        let result = Shell.run("/bin/ps", ["-o", "rss=,time=", "-p", String(own)])
        suite.expect(result.status == 0 && Support.processReading(result.output) != nil,
                     "this Mac's ps gives memory and processor time in the expected form: \(result.output)")
        let listing = Shell.run("/bin/ps", ["-Aceo", "pid,comm"])
        guard let server = Support.windowServerPID(inProcessList: listing.output) else {
            // A Mac without a screen session has no such process to read.
            suite.expect(!listing.output.contains("WindowServer"), "WindowServer is found when it runs")
            return
        }
        let display = Shell.run("/bin/ps", ["-o", "rss=,time=", "-p", String(server)])
        suite.expect(display.status == 0 && Support.processReading(display.output) != nil,
                     "WindowServer can be measured without a permission: \(display.output)")
    }
}
