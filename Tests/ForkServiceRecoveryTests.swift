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

/// The watched screenshots folder, with real files marked the way macOS marks
/// the ones it saves. Nothing is captured and no panel opens.
enum SystemCaptureScanTests {
    final class Queue {
        func async(execute work: @escaping () -> Void) { work() }
    }

    class State {
        static let captureAttribute = "com.apple.metadata:kMDItemIsScreenCapture"
        static let nativeCaptureAttribute = "com.apple.metadata:kMDItemScreenCaptureType"
        static var temporaryImages = true
        let queue = Queue()
        var folder: URL?
        var known: Set<String> = []
        var armedAt = Date(timeIntervalSinceNow: -60)
        var shown: [(url: URL, temporary: SystemCaptureTemporaryFile?)] = []
        func present(_ url: URL, temporary: SystemCaptureTemporaryFile?) { shown.append((url, temporary)) }
    }

    private static func save(_ name: String, in folder: URL, secondsAgo: TimeInterval) throws {
        let url = folder.appendingPathComponent(name)
        try Data(name.utf8).write(to: url)
        try FileManager.default.setAttributes([.creationDate: Date(timeIntervalSinceNow: -secondsAgo)],
                                              ofItemAtPath: url.path)
        for attribute in [State.captureAttribute, State.nativeCaptureAttribute] {
            _ = setxattr(url.path, attribute, "1", 1, 0, 0)
        }
    }

    static func run(_ suite: TestSuite) {
        let files = FileManager.default
        let folder = files.temporaryDirectory.appendingPathComponent("captures-\(UUID().uuidString)", isDirectory: true)
        defer { try? files.removeItem(at: folder) }
        do {
            try files.createDirectory(at: folder, withIntermediateDirectories: true)
            let service = Service()
            service.folder = folder
            State.temporaryImages = true

            try save("Main display.png", in: folder, secondsAgo: 4)
            try save("Second display.png", in: folder, secondsAgo: 2)
            service.scan()
            suite.expect(service.shown.count == 1
                         && service.shown.first?.url.lastPathComponent == "Second display.png"
                         && service.shown.first?.temporary != nil,
                         "two displays captured at once open one panel, for the last file saved")
            suite.expect(files.fileExists(atPath: folder.appendingPathComponent("Main display.png").path),
                         "a screenshot the panel does not show stays in the folder")

            service.shown = []
            suite.expect(!files.fileExists(atPath: folder.appendingPathComponent("Second display.png").path),
                         "the screenshot on the panel is kept only when it is saved")
            service.scan()
            suite.expect(service.shown.isEmpty, "a screenshot left in the folder is not announced again")

            State.temporaryImages = false
            try save("Kept.png", in: folder, secondsAgo: 1)
            service.scan()
            suite.expect(service.shown.count == 1 && service.shown.first?.temporary == nil
                         && files.fileExists(atPath: folder.appendingPathComponent("Kept.png").path),
                         "with the option off, macOS keeps every file it saved")
        } catch {
            suite.expect(false, "the screenshots folder could be prepared: \(error)")
        }
    }
}

/// Restarting Finder, with a Finder that may be busy copying files.
enum FinderRestartTests {
    final class Queue {
        var delayed: [() -> Void] = []
        func asyncAfter(deadline: DispatchTime, execute work: @escaping () -> Void) { delayed.append(work) }
        func advance() { let due = delayed; delayed = []; due.forEach { $0() } }
    }

    final class Finder {
        let isBusy: Bool
        var isTerminated = false
        init(isBusy: Bool = false) { self.isBusy = isBusy }
        func terminate() { if !isBusy { isTerminated = true } }
    }

    class State {
        let queue = Queue()
        var needsRestart = true
        var running = [Finder()]
        var opened = 0
        func finders() -> [Finder] { running.filter { !$0.isTerminated } }
        func openApplication(at url: URL, configuration: Void) { opened += 1 }
    }

    static func run(_ suite: TestSuite) {
        let ready = Service()
        ready.restartFinder()
        ready.running.append(Finder())
        ready.queue.advance()
        suite.expect(ready.running[0].isTerminated && ready.opened == 0 && !ready.needsRestart,
                     "Finder is asked to leave and macOS brings it back")

        let gone = Service()
        gone.restartFinder()
        gone.queue.advance()
        suite.expect(gone.opened == 1 && !gone.needsRestart, "a Finder nobody brought back is opened again")

        let busy = Service()
        busy.running = [Finder(isBusy: true)]
        busy.restartFinder()
        busy.queue.advance()
        suite.expect(!busy.running[0].isTerminated && busy.opened == 0 && busy.needsRestart,
                     "a Finder copying files is left alone and the restart stays on offer")
    }
}

enum NightShiftChangeTests {
    final class Client: NSObject {
        var changed: (() -> Void)?
        @objc(setStatusNotificationBlock:) func setStatusNotificationBlock(_ block: @escaping () -> Void) { changed = block }
    }

    class State {
        var client: NSObject? = Client()
        var isSupported = true
        var refreshes = 0
        func refresh() { refreshes += 1 }
    }

    static func run(_ suite: TestSuite) {
        let service = Service()
        service.observeChanges()
        (service.client as? Client)?.changed?()
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05))
        suite.expect(service.refreshes == 1, "Night Shift changed by the schedule is read again without polling")

        let older = Service()
        older.client = NSObject()
        older.observeChanges()
        suite.expect(older.refreshes == 0, "a system without the notice keeps Night Shift working on demand")
    }
}

enum PresentationCoverTests {
    class State {
        var isActive = true
        var coversIcons = true
        var covers = 1
        var displays = 1
        func removeCovers() { covers = 0 }
        func showCovers() { covers = displays }
    }

    static func run(_ suite: TestSuite) {
        let service = Service()
        service.displays = 0
        service.screensChanged()
        service.displays = 2
        service.screensChanged()
        suite.expect(service.covers == 2, "the desktop icons stay hidden after every display went away and came back")

        let uncovered = Service()
        uncovered.coversIcons = false
        uncovered.covers = 0
        uncovered.screensChanged()
        suite.expect(uncovered.covers == 0, "a presentation that shows the desktop icons never covers them")
    }
}
