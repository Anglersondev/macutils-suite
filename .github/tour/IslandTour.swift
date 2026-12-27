import AppKit
import SwiftUI

enum IslandTour {
    static var on = false
    static var music = false
    static var camera = false
    static var events: [NotchCalendarEvent] {
        let now = Date()
        func event(_ id: String, _ title: String, _ start: Double, _ length: Double, _ color: NotchCalendarColor) -> NotchCalendarEvent {
            NotchCalendarEvent(id: id, title: title, calendar: "Trabalho", start: now.addingTimeInterval(start * 60),
                               end: now.addingTimeInterval((start + length) * 60), allDay: false, location: "Recepção",
                               meetingURL: id == "a" ? URL(string: "https://meet.google.com/abc") : nil, color: color)
        }
        return [event("a", "Reunião com fornecedores", 12, 60, .init(red: 0.35, green: 0.65, blue: 1)),
                event("b", "Check-in do grupo", 150, 30, .init(red: 0.3, green: 0.8, blue: 0.4)),
                event("c", "Fechamento do mês", 1500, 90, .init(red: 1, green: 0.6, blue: 0.2))]
    }

    static func cpu() -> Double {
        var usage = rusage()
        getrusage(RUSAGE_SELF, &usage)
        func s(_ t: timeval) -> Double { Double(t.tv_sec) + Double(t.tv_usec) / 1e6 }
        return s(usage.ru_utime) + s(usage.ru_stime)
    }

    static func start(_ out: String) {
        on = true
        let d = UserDefaults.standard
        for feature in AppFeature.allCases { d.set(true, forKey: feature.availabilityKey) }
        for key in [DefaultsKey.notchEnabled, DefaultsKey.notchTimerEnabled, DefaultsKey.notchCalendarEnabled,
                    DefaultsKey.notchMusicActivity, DefaultsKey.notchKeepAwakeActivity, DefaultsKey.notchLyricsEnabled,
                    DefaultsKey.notchQueueEnabled, DefaultsKey.notchDownloadsEnabled, DefaultsKey.notchWatchEnabled,
                    DefaultsKey.notchAgentsEnabled, DefaultsKey.notchCalendarCountdown, DefaultsKey.notchBattery,
                    DefaultsKey.brightnessControlEnabled, DefaultsKey.notchBrightness, DefaultsKey.clipboardHistoryEnabled,
                    DefaultsKey.notchTrackChange, DefaultsKey.notchMicrophone] { d.set(true, forKey: key) }
        d.set(false, forKey: DefaultsKey.notchTimerSoundEnabled)
        d.set(false, forKey: DefaultsKey.notchOpenOnHover)
        d.set("", forKey: DefaultsKey.notchHiddenControls)
        d.set("spacious", forKey: DefaultsKey.notchSize)
        music = true
        let island = NotchService.shared, player = NotchMusicService.shared, timer = NotchTimerService.shared
        island.syncWithPreferences()
        var steps: [(Double, () -> Void)] = []
        func step(_ wait: Double = 0.9, _ action: @escaping () -> Void) { steps.append((wait, action)) }
        func shot(_ name: String) { step(0.2) { shoot(out + "/" + name) } }
        func page(_ name: String, _ module: NotchModule) {
            step { island.open(module) }
            shot(name)
        }
        for mode in ["c", "n"] {
            step(1.5) { island.collapse(); camera = mode == "n"; island.syncWithPreferences() }
            step { player.tourStop() }
            shot("\(mode)-00-rest")
            step { player.tourPlay(title: "Golden Hour Drive", artist: "Demo Artist", elapsed: 74, duration: 214) }
            shot("\(mode)-01-strip-music")
            for module in NotchModule.allCases where module != .camera && module != .agents { page("\(mode)-10-\(module.rawValue)", module) }
            step { player.tourFail(true); island.open(.music) }
            shot("\(mode)-11-music-failed")
            step { player.tourFail(false); player.tourPlay(title: "Podcast sobre hotelaria: como receber bem", artist: "Canal Exemplo", elapsed: 1874, duration: 5400) }
            shot("\(mode)-12-music-long")
            step { player.tourStop() }
            shot("\(mode)-13-music-idle")
            step { island.open(.controls) }
            step { island.toggleSections() }
            shot("\(mode)-14-sections")
            for kind in [NotchTimerMode.pomodoro, .stopwatch, .timer] {
                step { UserDefaults.standard.set(kind.rawValue, forKey: DefaultsKey.notchTimerMode); island.open(.timer) }
                shot("\(mode)-15-timer-setup-\(kind.rawValue)")
            }
            step { timer.start(mode: .timer, minutes: 15); island.open(.timer) }
            shot("\(mode)-16-timer-running")
            step { timer.tourShorten(280) }
            shot("\(mode)-16b-timer-later")
            step { timer.tourFinish(); island.open(.timer) }
            shot("\(mode)-16c-timer-finished")
            step { timer.cancel(); timer.start(mode: .timer, minutes: 90); island.open(.timer) }
            shot("\(mode)-16d-timer-hours")
            step { timer.cancel(); timer.start(mode: .stopwatch, minutes: 0); island.open(.timer) }
            shot("\(mode)-16e-stopwatch")
            step { timer.cancel(); timer.start(mode: .timer, minutes: 15); KeepAwakeManager.shared.activate(minutes: 60); island.open(.controls) }
            shot("\(mode)-17-controls-timer")
            step(1.2) { KeepAwakeManager.shared.deactivate(reason: .manual); island.collapse() }
            shot("\(mode)-18-strip-timer")
            step { timer.cancel(); timer.start(mode: .pomodoro, minutes: 15); island.open(.timer) }
            shot("\(mode)-19-pomodoro-running")
            step { timer.cancel(); island.collapse() }
            step(1.2) { NotchCalendarService.shared.tourCountdown(events[0]) }
            shot("\(mode)-20-strip-calendar")
            step(1.2) { NotchCalendarService.shared.tourCountdown(nil); KeepAwakeManager.shared.activate(minutes: 60) }
            shot("\(mode)-21-strip-awake")
            step(1.2) { KeepAwakeManager.shared.deactivate(reason: .manual) }
            step { island.show(NotchNotice(event: .battery, title: "Bateria fraca", detail: "20% · 1h12", symbol: "battery.25", tone: .warning)) }
            shot("\(mode)-22-notice-battery")
            step(4.5) {}
            step { island.show(NotchNotice(event: .battery, title: "Carregando", detail: "48%", symbol: "battery.100.bolt", tone: .positive)) }
            shot("\(mode)-22b-notice-charging")
            step(4.5) { _ = island.showBrightness(0.6) }
            step(0.4) { _ = island.showBrightness(0.65) }
            shot("\(mode)-23-notice-brightness")
            step(2.5) { island.show(NotchNotice(event: .download, title: "Download concluído", detail: "relatorio.pdf", symbol: "arrow.down.circle.fill")) }
            shot("\(mode)-24-notice-download")
            step(7) {}
        }
        // What the closed island costs, idle and counting.
        var mark = 0.0
        step(20) { mark = cpu() }
        step(3) { print("CPU idle 20s:", cpu() - mark); timer.start(mode: .timer, minutes: 15) }
        step(20) { mark = cpu() }
        step(3) { print("CPU timer strip 20s:", cpu() - mark); timer.cancel(); player.tourPlay(title: "Golden Hour Drive", artist: "Demo Artist", elapsed: 74, duration: 214) }
        step(20) { mark = cpu() }
        step(3) { print("CPU music strip 20s:", cpu() - mark); exit(0) }
        func run(_ index: Int) {
            guard index < steps.count else { return }
            steps[index].1()
            DispatchQueue.main.asyncAfter(deadline: .now() + steps[index].0) { run(index + 1) }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 6) { run(0) }
    }

    static func shoot(_ path: String) {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
        task.arguments = ["-x", "-R", "152,0,720,460", path + ".png"]
        try? task.run()
        task.waitUntilExit()
        print("shot", path)
    }
}
