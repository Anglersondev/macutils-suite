// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

enum MouseSensitivityTests {
    static func run(_ suite: TestSuite) {
        let larger = MouseSensitivitySupport.estimate(currentDPI: " 800 ", desiredDPI: "1200",
                                                       baseSpeed: 1.0)
        suite.expect(larger?.ratio == 1.5 && larger?.hitLimit == false,
                     "800 to 1200 has an exact ratio of 1.5")
        let atLimit = MouseSensitivitySupport.estimate(currentDPI: "400", desiredDPI: "1600",
                                                        baseSpeed: 1.0)
        suite.expect(atLimit?.speed == 3.0 && atLimit?.hitLimit == true,
                     "an estimate above the native slider range is reported as limited")
        let same = MouseSensitivitySupport.estimate(currentDPI: "800", desiredDPI: "800",
                                                     baseSpeed: 0.75)
        suite.expect(same?.speed == 0.75, "equal DPI retains the starting speed")
        suite.expect(MouseSensitivitySupport.estimate(currentDPI: "0", desiredDPI: "800",
                                                       baseSpeed: 1.0) == nil,
                     "zero DPI is not a valid divisor")
        runLinearSpeed(suite)
    }

    private static func runLinearSpeed(_ suite: TestSuite) {
        typealias Support = MouseAccelerationSupport
        let exact = MouseSensitivitySupport.linear(currentDPI: "800", desiredDPI: "1600", baseSpeed: 1.5)
        suite.expect(exact?.speed == 3 && exact?.hitLimit == false,
                     "without acceleration the DPI ratio multiplies the speed exactly")
        let tooFast = MouseSensitivitySupport.linear(currentDPI: "400", desiredDPI: "3200", baseSpeed: 2)
        suite.expect(tooFast?.speed == Support.speedRange.upperBound && tooFast?.hitLimit == true,
                     "a DPI ratio past the fastest speed is reported as limited")

        suite.expect(Support.sanitizedSpeed(.nan) == 1 && Support.sanitizedSpeed(.infinity) == 1
                && Support.sanitizedSpeed(0) == 1 && Support.sanitizedSpeed(-2) == 1,
                     "an unreadable saved speed falls back to the mouse's own movement")
        suite.expect(Support.sanitizedSpeed(0.001) == 0.1 && Support.sanitizedSpeed(99) == 10
                && Support.sanitizedSpeed(1.23456) == 1.23,
                     "speeds stay inside the range with two decimals")
        suite.expect(Support.sliderPosition(for: 1) == 0 && Support.speed(atSliderPosition: 0) == 1
                && Support.speed(atSliderPosition: -1) == 0.1 && Support.speed(atSliderPosition: 1) == 10
                && Support.speed(atSliderPosition: 7) == 10,
                     "the slider keeps the normal speed in the middle and the limits at its ends")
        suite.expect(Support.speed(atSliderPosition: 0.01) == 1 && Support.speed(atSliderPosition: 0.05) == 1.12,
                     "the slider settles on the normal speed only right beside it")
        suite.expect(Support.speedPresets.allSatisfy {
            Support.speedRange.contains($0) && Support.sanitizedSpeed($0) == $0
                && Support.speed(atSliderPosition: Support.sliderPosition(for: $0)) == $0
        }, "every ready-made speed survives the trip through the slider")
        suite.expect(Support.speed(fromText: "1,5") == 1.5 && Support.speed(fromText: " 1.5× ") == 1.5
                && Support.speed(fromText: "50") == 10,
                     "a typed speed accepts either decimal mark and stays in range")
        suite.expect(Support.speed(fromText: "") == nil && Support.speed(fromText: "abc") == nil
                && Support.speed(fromText: "0") == nil && Support.speed(fromText: "-1") == nil,
                     "a typed value that is not a speed changes nothing")

        let mouse = Support.mouseAccelerationKey
        suite.expect(Support.targetValue(for: mouse, originalIsBoolean: false, speed: 1).rawValue == -1
                && Support.targetValue(for: mouse, originalIsBoolean: false, speed: 1.5).rawValue == 98_304
                && Support.targetValue(for: mouse, originalIsBoolean: false, speed: 0.5).rawValue == 32_768,
                     "the normal speed switches the curve off and any other becomes a fixed-point multiplier")
        suite.expect(Support.targetValue(for: Support.pointerAccelerationKey, originalIsBoolean: false,
                                         speed: 2).rawValue == -1,
                     "a device outside linear scaling never gets a speed macOS would read as acceleration")

        let saved = MouseAccelerationStoredValue(rawValue: 45_056, isBoolean: false)
        let off = MouseAccelerationStoredValue(rawValue: -1, isBoolean: false)
        let chosen = MouseAccelerationStoredValue(rawValue: 57_344, isBoolean: false)
        suite.expect(Support.newerOriginal(live: chosen, applied: off, original: saved) == chosen,
                     "a tracking speed changed in System Settings is the one given back later")
        suite.expect(Support.newerOriginal(live: off, applied: off, original: saved) == nil
                && Support.newerOriginal(live: saved, applied: off, original: saved) == nil
                && Support.newerOriginal(live: off, applied: chosen, original: saved) == nil,
                     "this app's own values never replace the saved tracking speed")

        suite.expect(Support.original(live: off, system: saved) == saved,
                     "a mouse left without acceleration by a lost recovery gets the system's tracking speed back")
        suite.expect(Support.original(live: off, system: off) == off
                && Support.original(live: chosen, system: saved) == chosen,
                     "acceleration turned off for the whole system, or a mouse's own speed, is kept as found")

        var journal = MouseAccelerationRecoveryJournal(bootTime: 7, entries: [])
        suite.expect(journal.isEmpty, "a journal with nothing saved is finished")
        journal.linearScalingOriginal = MouseAccelerationStoredValue(rawValue: 0, isBoolean: false)
        suite.expect(!journal.isEmpty, "the system's linear scaling keeps the recovery open without any mouse")
        let older = #"{"bootTime":7,"entries":[]}"#
        suite.expect((try? JSONDecoder().decode(MouseAccelerationRecoveryJournal.self, from: Data(older.utf8)))?
                        .isEmpty == true,
                     "a journal written by an earlier version still opens")

        let captions = AppLanguage.allCases.map(MouseLinearSpeedStrings.caption)
        suite.expect(captions.allSatisfy { $0.contains("1×") } && Set(captions).count >= captions.count - 1,
                     "every language explains the normal speed in its own words")

        let launch = (try? String(contentsOfFile: "Sources/MacUtilsSuite/main.swift", encoding: .utf8)) ?? ""
        let recovery = launch.range(of: "MouseAccelerationService.recoverPendingAtLaunch()")
        suite.expect(["SelfTest.runAndExit()", "SensorDump.runAndExit()"].allSatisfy { name in
            guard let recovery, let command = launch.range(of: name) else { return false }
            return command.lowerBound < recovery.lowerBound
        }, "a diagnostic beside the open app leaves its mouse settings alone")
    }
}
