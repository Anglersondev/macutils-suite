def sub(path, pairs, extra=""):
    s = open(path).read()
    for a, b in pairs:
        assert s.count(a) == 1, (path, a, s.count(a))
        s = s.replace(a, b)
    open(path, "w").write(s + extra)

R = "Sources/MacUtilsSuite/"
sub(R + "App/AppDelegate.swift", [('''            #if MACUTILSSUITE_DEVELOPMENT
            if CommandLine.arguments.contains("--preview-notch-tour") {''', '''            if let out = ProcessInfo.processInfo.environment["TOUR"] {
                IslandTour.start(out)
                return
            }
            #if MACUTILSSUITE_DEVELOPMENT
            if CommandLine.arguments.contains("--preview-notch-tour") {''')])
sub(R + "Services/Notch/NotchService.swift", [
    ("NotchGeometry(screen: screen.frame, safeAreaTop: screen.safeAreaInsets.top,\n                             cameraWidth: cameraWidth, physicalCameraX: screen.auxiliaryTopLeftArea?.maxX,",
     "NotchGeometry(screen: screen.frame, safeAreaTop: IslandTour.camera ? 32 : screen.safeAreaInsets.top,\n                             cameraWidth: IslandTour.camera ? 184 : cameraWidth, physicalCameraX: IslandTour.camera ? screen.frame.midX - 92 : screen.auxiliaryTopLeftArea?.maxX,")],
    '''
extension NotchService {
    func tourPower(_ reading: PowerReading) { power = reading; objectWillChange.send() }
}
''')
sub(R + "Services/Notch/NotchMusicService.swift", [
    ("    func start() {\n", "    func start() {\n        if IslandTour.music { return }\n"),
    ("    func stop() {\n", "    func stop() {\n        if IslandTour.music { return }\n"),
], '''
extension NotchMusicService {
    func tourPlay(title: String, artist: String, elapsed: Double, duration: Double, playing: Bool = true) {
        let context = NotchPlaybackContext(pid: getpid(), revision: UUID())
        let image = NSImage(size: NSSize(width: 320, height: 320), flipped: false) { rect in
            NSGradient(colors: [.systemOrange, .systemPink, .systemPurple])?.draw(in: rect, angle: 60); return true
        }
        artwork = image
        artworkTint = NotchArtworkTint(red: 0.95, green: 0.25, blue: 0.5)
        playback = NotchPlayback(track: RadialNowPlayingSnapshot(title: title, artist: artist, album: nil, artworkData: nil,
                                                                 appBundleIdentifier: "com.apple.Safari", appPID: getpid()),
                                 isPlaying: playing, elapsed: elapsed, duration: duration, rate: 1, sampledAt: Date(), canSeek: true,
                                 commandContext: context, canSendCommandsDirectly: true)
        awaitingPlayback = false
    }
    func tourStop() { playback = nil; artwork = nil; artworkTint = nil; awaitingPlayback = false }
    func tourFail(_ failed: Bool) { commandFailed = failed }
}
''')
sub(R + "Services/Notch/NotchCalendarService.swift", [
    ("    func refresh(knownAccess: EKAuthorizationStatus? = nil) {\n", "    func refresh(knownAccess: EKAuthorizationStatus? = nil) {\n        if IslandTour.on { events = IslandTour.events; loading = false; return }\n")],
    '''
extension NotchCalendarService {
    func tourCountdown(_ event: NotchCalendarEvent?) { countdown = event.map { NotchCalendarCountdown(event: $0, ongoing: false) } }
}
''')
sub(R + "Services/Notch/NotchTimerService.swift", [], '''
extension NotchTimerService {
    func tourFinish() { session.finishIfDue(at: .greatestFiniteMagnitude) }
    func tourShorten(_ seconds: Double) { session.pause(at: now + seconds); session.resume(at: now) }
}
''')
open(R + "Support/IslandTour.swift", "w").write(open(".github/tour/IslandTour.swift").read())
