// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// The island's quick actions and what it says about the battery: more time
/// and a second run for a timer, the jumps inside a long recording, how often
/// a closed timer wakes, and which change of the Mac's power is news.
enum NotchQuickActionTests {
    static func run(_ suite: TestSuite) {
        addedTimeContracts(suite)
        addedTimeLayoutContracts(suite)
        startAgainContracts(suite)
        tickContracts(suite)
        durationContracts(suite)
        jumpContracts(suite)
        powerContracts(suite)
    }

    private static func addedTimeContracts(_ suite: TestSuite) {
        var session = NotchTimerSession()
        suite.expect(!session.canAdd(minutes: 1, at: 0), "a timer that never started has nothing to add to")
        session.start(mode: .timer, minutes: 10, now: 100)
        session.add(minutes: 5, at: 160)
        suite.expect(session.isRunning && session.deadline == 100 + 900 && session.reading(at: 160) == 840,
                     "time added to a running timer moves its end by that much")
        session.pause(at: 160)
        session.add(minutes: 1, at: 5_000)
        suite.expect(session.isPaused && session.reading(at: 9_000) == 900, "a paused timer gains the time and stays paused")
        session.resume(at: 10_000)
        suite.expect(session.deadline == 10_900, "resuming runs from the longer reading")
        suite.expect(session.finishIfDue(at: 10_900) && session.completed, "the longer timer still ends")
        session.add(minutes: 5, at: 11_000)
        suite.expect(session.isRunning && !session.completed && session.deadline == 11_300,
                     "a timer that rang runs on from now, not from when it rang")
        for minutes in [0, -5] {
            suite.expect(!session.canAdd(minutes: minutes, at: 11_000), "only more time can be added: \(minutes)")
        }

        var ring = NotchTimerSession()
        suite.expect(ring.fractionLeft(at: 0) == nil, "no countdown, no ring")
        ring.start(mode: .timer, minutes: 10, now: 0)
        suite.expect(ring.fractionLeft(at: 0) == 1 && ring.fractionLeft(at: 300) == 0.5, "the ring empties as the time runs out")
        ring.add(minutes: 5, at: 300)
        suite.expect(ring.length == 900 && ring.fractionLeft(at: 300) == 600.0 / 900, "added time makes the whole longer, never more than full")
        ring.finishIfDue(at: 900)
        ring.add(minutes: 1, at: 1_000)
        suite.expect(ring.length == 60 && ring.fractionLeft(at: 1_000) == 1, "a minute after the end is a whole of its own")

        var long = NotchTimerSession()
        long.start(mode: .timer, minutes: 180, now: 0)
        suite.expect(!long.canAdd(minutes: 1, at: 0) && long.canAdd(minutes: 1, at: 60) && !long.canAdd(minutes: 5, at: 60),
                     "added time never passes the three hours the clock can read")
        long.add(minutes: 5, at: 60)
        suite.expect(long.reading(at: 60) == 180 * 60 - 60, "a refused addition changes nothing")

        var stopwatch = NotchTimerSession()
        stopwatch.start(mode: .stopwatch, minutes: 1, now: 0)
        suite.expect(!stopwatch.canAdd(minutes: 1, at: 10) && stopwatch.fractionLeft(at: 10) == nil,
                     "a stopwatch has no end to move or to count down to")

        var cycle = NotchTimerSession()
        cycle.start(mode: .pomodoro, minutes: 1, now: 0,
                    configuration: NotchPomodoroConfiguration(focusMinutes: 25, totalSessions: 1))
        cycle.add(minutes: 5, at: 0)
        suite.expect(cycle.deadline == 1_800, "a focus session can run a little longer")
        cycle.finishIfDue(at: 1_800)
        suite.expect(cycle.cycleFinished && !cycle.canAdd(minutes: 5, at: 1_800),
                     "a session already counted moves on instead of growing")
    }

    /// The buttons that add time give way before the clock is cut.
    private static func addedTimeLayoutContracts(_ suite: TestSuite) {
        for language in AppLanguage.allCases {
            let locale = Locale(identifier: language.rawValue)
            func choices(_ width: CGFloat, hours: Bool) -> [Int] {
                NotchTimerSupport.ActiveRow.addedMinutes(width: width, showsHours: hours, locale: locale)
            }
            suite.expect(choices(NotchLayout.timerContentWidth, hours: false).contains(5),
                         "the timer's own width always has room to add five minutes, in \(language.rawValue)")
            suite.expect(choices(200, hours: false).isEmpty && choices(600, hours: true) == [1, 5],
                         "a row with no room adds nothing and a wide one adds either, in \(language.rawValue)")
            var last = 0
            for width in stride(from: CGFloat(200), through: 600, by: 10) {
                let short = choices(width, hours: false).count, long = choices(width, hours: true).count
                suite.expect(long <= short && short >= last, "more width never offers less, in \(language.rawValue) at \(width)")
                last = short
            }
        }
    }

    private static func startAgainContracts(_ suite: TestSuite) {
        var session = NotchTimerSession()
        session.start(mode: .timer, minutes: 7, now: 0)
        suite.expect(!session.canStartAgain, "a running timer is not started again")
        session.add(minutes: 5, at: 0)
        session.finishIfDue(at: 720)
        suite.expect(session.canStartAgain, "a timer that rang can run once more")
        session.startAgain(at: 1_000)
        suite.expect(session.isRunning && session.deadline == 1_420, "it runs its own length again, without the time added")

        let configuration = NotchPomodoroConfiguration(focusMinutes: 25, totalSessions: 2)
        var cycle = NotchTimerSession()
        cycle.start(mode: .pomodoro, minutes: 1, now: 0, configuration: configuration)
        cycle.finishIfDue(at: 1_500)
        suite.expect(cycle.canStartNext && !cycle.canStartAgain, "between phases a Pomodoro offers its next one")
        cycle.startNext(at: 1_500); cycle.finishIfDue(at: 1_800)
        cycle.startNext(at: 1_800); cycle.finishIfDue(at: 3_300)
        suite.expect(cycle.cycleFinished && cycle.canStartAgain, "a finished cycle can start over")
        cycle.startAgain(at: 4_000, configuration: configuration)
        suite.expect(cycle.phase == .focus && cycle.sessionNumber == 1 && cycle.deadline == 5_500,
                     "a new cycle begins with its first focus session")
    }

    /// The closed island draws a clock only when its text changes, and never
    /// misses a change.
    private static func tickContracts(_ suite: TestSuite) {
        let locale = Locale(identifier: "en-US")
        let date = Date(timeIntervalSinceReferenceDate: 800_000_000)
        for (mode, minutes, span) in [(NotchTimerMode.timer, 64, 64.0 * 60), (.timer, 150, 9_000), (.stopwatch, 1, 3_900)] {
            var session = NotchTimerSession()
            session.start(mode: mode, minutes: minutes, now: 0)
            let start = 0.37
            let ticks = NotchTimerSupport.compactTicks(for: session, at: start, date: date)
                .prefix { $0.timeIntervalSince(date) < span }.map { $0.timeIntervalSince(date) + start }
            suite.expect(ticks.first == start, "a timeline draws its first entry at once: \(mode)")
            var shown = "", drawn = 0, late = 0
            var next = ticks.makeIterator()
            var upcoming = next.next()
            for step in stride(from: start, to: span - 0.5, by: 0.25) {
                while let tick = upcoming, tick <= step {
                    shown = NotchTimerSupport.compactText(for: session, at: tick, locale: locale)
                    drawn += 1
                    upcoming = next.next()
                }
                let reading = session.reading(at: step)
                let sinceChange = reading.truncatingRemainder(dividingBy: 1)
                // Right at a change the tick follows it by a moment.
                guard sinceChange > 0.05, sinceChange < 0.95 else { continue }
                if shown != NotchTimerSupport.compactText(for: session, at: step, locale: locale) { late += 1 }
            }
            suite.expect(late == 0, "the closed island always shows the current reading: \(mode) \(minutes), \(late) late")
            let seconds = mode == .stopwatch ? 3_600 : 60
            suite.expect(drawn <= seconds + Int(span / 60) + 2,
                         "it wakes once a minute wherever the reading has no seconds: \(mode) \(minutes), \(drawn) draws")
        }
        for (reading, expected) in [(7_199.5, 7_140), (3_660.5, 3_660), (3_659.5, 3_599), (3_599.5, 3_599), (3_599, 3_539),
                                    (61, 59), (59.5, 59), (59, 58), (1, 0), (0.4, 0)] as [(TimeInterval, TimeInterval)] {
            let next = NotchTimerSupport.nextCompactChange(after: reading, countsUp: false)
            suite.expect(next == expected, "a countdown at \(reading) next changes at \(expected), not \(String(describing: next))")
        }
        for reading in [0, -1, .nan, .infinity] as [TimeInterval] {
            suite.expect(NotchTimerSupport.nextCompactChange(after: reading, countsUp: false) == nil,
                         "a countdown with nothing left never wakes again: \(reading)")
        }
        suite.expect(NotchTimerSupport.nextCompactChange(after: 59.2, countsUp: true) == 60
               && NotchTimerSupport.nextCompactChange(after: 3_600, countsUp: true) == 3_660
               && NotchTimerSupport.nextCompactChange(after: 400_000, countsUp: true) == nil,
               "a stopwatch wakes each second for an hour, then each minute, until its clock is full")
    }

    private static func durationContracts(_ suite: TestSuite) {
        let locale = Locale(identifier: "en-US")
        suite.expect(NotchTimerSupport.durationText(42 * 60, locale: locale) == "42m"
               && NotchTimerSupport.durationText(5_700, locale: locale) == "1h35"
               && NotchTimerSupport.durationText(11 * 3_600, locale: locale) == "11h00",
               "the battery's time left reads in the island's own shapes past three hours")
        suite.expect(NotchTimerSupport.spokenDuration(300, locale: locale) == "5 minutes"
               && NotchTimerSupport.spokenDuration(60, locale: locale) == "1 minute"
               && NotchTimerSupport.spokenDuration(41.2, locale: locale) == "42 seconds"
               && NotchTimerSupport.spokenDuration(5_400, locale: locale) == "1 hour, 30 minutes",
               "VoiceOver hears whole words")
        for language in AppLanguage.allCases {
            let strings = NotchQuickActionStrings.localized(language)
            suite.expect(strings.addTime.components(separatedBy: "%@").count == 2
                   && strings.back15.contains("15") && strings.forward15.contains("15") && strings.back15 != strings.forward15,
                   "each quick action says how much, in \(language.rawValue)")
        }
    }

    private static func jumpContracts(_ suite: TestSuite) {
        suite.expect(!NotchPlaybackJump.replacesSkips(duration: 240, canSeek: true, skips: true)
               && NotchPlaybackJump.replacesSkips(duration: 3_600, canSeek: true, skips: true)
               && !NotchPlaybackJump.replacesSkips(duration: 3_600, canSeek: false, skips: true),
               "songs keep their skip buttons; a long recording the player can move inside jumps")
        suite.expect(NotchPlaybackJump.replacesSkips(duration: 400, canSeek: true, skips: false)
               && !NotchPlaybackJump.replacesSkips(duration: 30, canSeek: true, skips: false)
               && !NotchPlaybackJump.replacesSkips(duration: .infinity, canSeek: true, skips: false),
               "a video with nothing to skip to jumps instead of leaving two empty places, a live stream does not")

        let sampled = Date(timeIntervalSinceReferenceDate: 800_000_000)
        let context = NotchPlaybackContext(pid: 42, revision: UUID())
        func playback(at elapsed: TimeInterval, sampledAt: Date = sampled,
                      context: NotchPlaybackContext? = context) -> NotchPlayback {
            NotchPlayback(track: RadialNowPlayingSnapshot(title: "Set", artist: nil, album: nil, artworkData: nil,
                                                          appBundleIdentifier: "fm.player", appPID: 42),
                          isPlaying: true, elapsed: elapsed, duration: 3_600, rate: 1, sampledAt: sampledAt,
                          canSeek: true, commandContext: context)
        }
        let current = playback(at: 100)
        let press = sampled.addingTimeInterval(10)
        let first = NotchPlaybackJump(forward: true, in: current, after: nil, now: press)
        suite.expect(first.target == 125, "a jump starts from where the recording is now")
        let second = NotchPlaybackJump(forward: true, in: current, after: first, now: press.addingTimeInterval(0.2))
        suite.expect(second.target == 140, "a second press before the player answers goes further")
        let answered = playback(at: 140, sampledAt: press.addingTimeInterval(0.3))
        suite.expect(NotchPlaybackJump(forward: false, in: answered, after: second, now: press.addingTimeInterval(0.8)).lands(on: 125.5),
                     "once the player answers, its position counts again")
        suite.expect(NotchPlaybackJump(forward: true, in: current, after: first, now: press.addingTimeInterval(5)).target == 130,
                     "a player that ignored the jump is not jumped from where it never went")
        let other = playback(at: 100, context: NotchPlaybackContext(pid: 42, revision: UUID()))
        suite.expect(NotchPlaybackJump(forward: true, in: other, after: first, now: press.addingTimeInterval(0.2)).lands(on: 125.2),
                     "another recording never inherits a jump")
        suite.expect(NotchPlaybackJump(forward: false, in: playback(at: 4), after: nil, now: sampled).target == 0
               && NotchPlaybackJump(forward: true, in: playback(at: 3_595), after: nil, now: sampled).target == 3_600,
               "a jump stops at the recording's ends")
    }

    private static func powerContracts(_ suite: TestSuite) {
        typealias Reading = NotchPowerEvent.Reading
        func battery(_ percent: Int?) -> Reading { Reading(percent: percent) }
        func adapter(_ percent: Int?, charging: Bool) -> Reading {
            Reading(percent: percent, isCharging: charging, externalConnected: true)
        }
        let cases: [(Reading, Reading, NotchPowerEvent?, String)] = [
            (battery(60), adapter(60, charging: true), .charging, "the adapter starting a charge"),
            (battery(60), adapter(60, charging: false), .pluggedIn, "the adapter holding the charge"),
            (battery(100), adapter(100, charging: false), .charged, "the adapter on a full battery"),
            (adapter(99, charging: true), adapter(100, charging: false), .charged, "a charge that ends full"),
            (adapter(80, charging: true), adapter(80, charging: false), nil, "a charge held at its limit"),
            (adapter(80, charging: true), battery(80), .unplugged, "the adapter leaving a good charge"),
            (adapter(15, charging: true), battery(15), .low, "the adapter leaving a low charge"),
            (battery(21), battery(20), .low, "the first warning"),
            (battery(20), battery(19), nil, "no second warning for the same level"),
            (battery(11), battery(10), .low, "the last warning"),
            (battery(25), battery(8), .low, "one warning for a drop past both levels"),
            (adapter(21, charging: false), adapter(20, charging: false), nil, "a weak adapter losing charge is no reason to look for one"),
            (battery(nil), battery(15), nil, "a first reading is no news"),
            (battery(50), battery(49), nil, "an ordinary minute"),
        ]
        for (before, after, expected, name) in cases {
            let event = NotchPowerEvent.between(before, after)
            suite.expect(event == expected, "\(name): \(String(describing: event))")
        }

        let domain = "dev.anglerson.macutilssuite.tests.notch-power-levels"
        let defaults = UserDefaults(suiteName: domain)!
        defaults.removePersistentDomain(forName: domain)
        defer { defaults.removePersistentDomain(forName: domain) }
        suite.expect(NotchPowerEvent.levels(in: defaults) == [20, 10], "without colors of its own the battery warns at 20% and 10%")
        defaults.set(true, forKey: DefaultsKey.notchLowBatteryTint)
        defaults.set(15, forKey: DefaultsKey.notchLowBatteryThreshold)
        suite.expect(NotchPowerEvent.levels(in: defaults) == [15], "the warning follows the level that turns red")
        defaults.set(true, forKey: DefaultsKey.notchLowBatteryEarly)
        defaults.set(30, forKey: DefaultsKey.notchLowBatteryEarlyThreshold)
        suite.expect(NotchPowerEvent.levels(in: defaults) == [30, 15]
               && NotchPowerEvent.between(battery(31), battery(30), levels: [30, 15]) == .low
               && NotchPowerEvent.between(battery(21), battery(20), levels: [30, 15]) == nil,
               "and the one that turns amber")
    }
}

private extension NotchPlaybackJump {
    /// Dates this far from their reference keep about a tenth of a microsecond.
    func lands(on position: TimeInterval) -> Bool { abs(target - position) < 0.001 }
}
