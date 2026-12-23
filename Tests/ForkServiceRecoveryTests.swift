// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import CoreGraphics
import Foundation

/// Runs the production recovery of a disabled key remapping tap against
/// doubles. No tap is created and no input is posted.
enum KeyRemapTapTests {
    final class Queue {
        var pending: [() -> Void] = []
        func async(execute work: @escaping () -> Void) { pending.append(work) }
        func drain() { while !pending.isEmpty { pending.removeFirst()() } }
    }

    class State {
        let lock = NSLock()
        let queue = Queue()
        var tap: CFMachPort? = CFMachPortCreate(nil, nil, nil, nil)
        var table = KeyRemapSupport.Table(rules: [
            KeyRemapRule(source: .media(16), target: .system(.missionControl)),
        ])
        var mediaHeld: Set<Int> = [16]
        var specialCapture: ((KeyRemapSource) -> Void)?
        var trusted = true
        var sessionIsActive = true
        var enabled: [CFMachPort] = []
        var suspends = 0
        var syncs = 0
        func enable(tap: CFMachPort, enable: Bool) { if enable { enabled.append(tap) } }
        func suspend() { suspends += 1; tap = nil }
        func syncWithPreferences() { syncs += 1 }
    }

    static func run(_ suite: TestSuite) {
        let slow = Service()
        slow.recoverDisabledTap()
        slow.queue.drain()
        suite.expect(slow.enabled.count == 1 && slow.enabled.first === slow.tap && slow.suspends == 0,
                     "key remapping goes back on by itself after macOS switches its tap off")
        suite.expect(slow.mediaHeld.isEmpty,
                     "a media key release lost meanwhile does not swallow the next press")

        for (trusted, active, reason) in [(false, true, "a revoked permission"), (true, false, "another user's session")] {
            let refused = Service()
            refused.trusted = trusted
            refused.sessionIsActive = active
            refused.recoverDisabledTap()
            refused.queue.drain()
            suite.expect(refused.enabled.isEmpty && refused.suspends == 1 && refused.syncs == 1,
                         "\(reason) takes the remapping tap down instead of switching it back on")
        }

        let emptied = Service()
        emptied.table = KeyRemapSupport.Table()
        emptied.recoverDisabledTap()
        emptied.queue.drain()
        suite.expect(emptied.enabled.isEmpty && emptied.suspends == 1, "no rules left, no tap switched back on")
        emptied.tap = CFMachPortCreate(nil, nil, nil, nil)
        emptied.specialCapture = { _ in }
        emptied.recoverDisabledTap()
        suite.expect(emptied.enabled.count == 1, "recording a key keeps its tap even before the first rule")

        let stopped = Service()
        stopped.tap = nil
        stopped.recoverDisabledTap()
        stopped.queue.drain()
        suite.expect(stopped.enabled.isEmpty && stopped.suspends == 0 && stopped.syncs == 0,
                     "a tap its owner stopped on purpose stays off")

        let replaced = Service()
        replaced.trusted = false
        replaced.recoverDisabledTap()
        replaced.tap = CFMachPortCreate(nil, nil, nil, nil)
        replaced.queue.drain()
        suite.expect(replaced.suspends == 0, "a late notice never takes down the tap that replaced the old one")
    }
}

/// The Finder window size observer, with a Finder that is slow to answer.
enum FinderWindowSizerTests {
    final class Queue {
        var delayed: [() -> Void] = []
        func asyncAfter(deadline: DispatchTime, execute work: @escaping () -> Void) { delayed.append(work) }
        func advance() { let due = delayed; delayed = []; due.forEach { $0() } }
    }

    class State {
        let queue = Queue()
        var observer: Int?
        var observedPID: pid_t = 0
        var launchObserver: Int? = 1
        var refusals = 0
        var attempts = 0
        var finderPID: pid_t = 50
        func detach() { observer = nil; observedPID = 0 }
        func bundleID(of pid: pid_t) -> String? { pid == finderPID ? "com.apple.finder" : nil }
        func observe(_ pid: pid_t) -> Bool {
            attempts += 1
            guard refusals == 0 else { refusals -= 1; return false }
            observer = 1
            observedPID = pid
            return true
        }
    }

    static func run(_ suite: TestSuite) {
        let ready = Sizer()
        ready.attach(to: 50)
        ready.attach(to: 50)
        suite.expect(ready.attempts == 1 && ready.queue.delayed.isEmpty, "a Finder that answers is observed once")

        let slow = Sizer()
        slow.refusals = 2
        slow.attach(to: 50)
        slow.queue.advance()
        slow.queue.advance()
        suite.expect(slow.observedPID == 50 && slow.queue.delayed.isEmpty,
                     "a Finder still starting up is observed as soon as it answers")

        let silent = Sizer()
        silent.refusals = 100
        silent.attach(to: 50)
        for _ in 0..<10 { silent.queue.advance() }
        suite.expect(silent.attempts == 5 && silent.queue.delayed.isEmpty, "a Finder that never answers is left alone")

        let off = Sizer()
        off.refusals = 1
        off.attach(to: 50)
        off.launchObserver = nil
        off.queue.advance()
        suite.expect(off.observer == nil && off.attempts == 1, "switching the option off cancels the retry")

        let gone = Sizer()
        gone.refusals = 1
        gone.attach(to: 50)
        gone.finderPID = 51
        gone.queue.advance()
        suite.expect(gone.attempts == 1, "a retry never observes a process that is no longer Finder")
    }
}

enum ScreenTranslateModelTests {
    static func run(_ suite: TestSuite) {
        let model = ScreenTranslateModel(original: "Olá", target: "en")
        model.choose("fr")
        model.finish(.failed, for: "en")
        suite.expect(model.result == .translating, "a language the user left cannot report a failure on the card")
        model.finish(.done("Hello"), for: "en")
        suite.expect(model.translatedText == nil, "a late translation never shows under another language")
        model.finish(.done("Salut"), for: "fr")
        suite.expect(model.translatedText == "Salut" && model.saved == ["fr"], "the chosen language answers")
    }
}
