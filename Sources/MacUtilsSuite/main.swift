// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint
// Modifications Copyright (C) 2026 Anglerson

import AppKit

// Select backup mode before cleanup and diagnostic arguments can act. Invalid
// backup commands must leave files, input mappings and recovery journals alone.
if let command = SettingsBackupSupport.command(in: CommandLine.arguments) {
    SettingsBackup.runCommandAndExit(command)
}

SuperKeyMappingGuard.runIfRequestedAndExit()
Defaults.register()
let configuredFeatureKeys = SettingsBackup.applyConfigFileAtLaunch()
NotchControlItem.keyboardLightIsSupported = { BrightnessService.keyboardLightIsSupported }
MouseAccelerationGuard.runIfRequestedAndExit()
MouseAccelerationService.recoverPendingAtLaunch()

if CommandLine.arguments.contains("--selftest") {
    SelfTest.runAndExit()
}
if CommandLine.arguments.contains("--sensors") {
    SensorDump.runAndExit()
}
if CommandLine.arguments.contains("--uninstall") {
    Uninstaller.runAndExit()
}

if let i = CommandLine.arguments.firstIndex(of: "--mini-player-check") {
    let out = CommandLine.arguments[i + 1]
    let app = NSApplication.shared
    app.setActivationPolicy(.accessory)
    app.finishLaunching()
    let service = MiniPlayerService.shared
    func wait(_ s: Double) {
        let end = Date().addingTimeInterval(s)
        while Date() < end {
            if let e = app.nextEvent(matching: .any, until: Date().addingTimeInterval(0.02), inMode: .default, dequeue: true) { app.sendEvent(e) }
        }
    }
    func shot(_ name: String) {
        let p = Process(); p.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
        p.arguments = ["-x", "\(out)/\(name).png"]; try? p.run(); p.waitUntilExit()
    }
    func log(_ s: String) { print("CHECK \(s) frame=\(service.panel?.frame ?? .zero) web=\(service.webView?.frame.size ?? .zero) collapsed=\(service.collapsed) playback=\(service.playback)"); fflush(stdout) }
    func mouse(_ type: NSEvent.EventType, _ p: CGPoint, _ clicks: Int = 1) {
        let top = NSScreen.screens[0].frame.maxY
        CGWarpMouseCursorPosition(CGPoint(x: p.x, y: top - p.y)); wait(0.05)
        guard let w = service.panel else { return }
        let e = NSEvent.mouseEvent(with: type, location: w.convertPoint(fromScreen: p), modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                                   windowNumber: w.windowNumber, context: nil, eventNumber: 0, clickCount: clicks, pressure: type == .leftMouseUp ? 0 : 1)!
        w.sendEvent(e)
    }
    func click(_ p: CGPoint, _ n: Int = 1) {
        // SwiftUI buttons track in a loop, so the release is queued first.
        let w = service.panel!
        CGWarpMouseCursorPosition(CGPoint(x: p.x, y: NSScreen.screens[0].frame.maxY - p.y)); wait(0.1)
        let up = NSEvent.mouseEvent(with: .leftMouseUp, location: w.convertPoint(fromScreen: p), modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                                    windowNumber: w.windowNumber, context: nil, eventNumber: 0, clickCount: n, pressure: 0)!
        app.postEvent(up, atStart: false)
        mouse2(p, n, w); wait(0.6)
    }
    func mouse2(_ p: CGPoint, _ n: Int, _ w: NSWindow) {
        w.sendEvent(NSEvent.mouseEvent(with: .leftMouseDown, location: w.convertPoint(fromScreen: p), modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                                       windowNumber: w.windowNumber, context: nil, eventNumber: 0, clickCount: n, pressure: 1)!)
    }
    func drag(_ a: CGPoint, _ b: CGPoint) {
        mouse(.leftMouseDown, a)
        for t in [0.25, 0.5, 0.75, 1.0] { mouse(.leftMouseDragged, CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)) }
        mouse(.leftMouseUp, b); wait(0.4)
    }
    print("SCREEN", NSScreen.screens[0].frame, NSScreen.screens[0].visibleFrame)
    service.show(URL(string: "http://127.0.0.1:8123/")!)
    wait(6); log("opened"); shot("1-aberto")
    var f = service.panel!.frame
    drag(CGPoint(x: f.maxX - 5, y: f.minY + 5), CGPoint(x: f.maxX + 195, y: f.minY - 145)); log("corner resize +200,+150"); shot("2-redimensionado")
    f = service.panel!.frame
    click(CGPoint(x: f.maxX - 18, y: f.maxY - 16)); log("chevron folds"); shot("3-recolhido")
    f = service.panel!.frame
    click(CGPoint(x: f.minX + 46, y: f.maxY - 16)); wait(0.5); log("tab play/pause"); shot("4-pausado")
    click(CGPoint(x: f.minX + 46, y: f.maxY - 16)); wait(0.5); log("tab play/pause again")
    drag(CGPoint(x: f.midX, y: f.maxY - 16), CGPoint(x: f.midX - 300, y: f.maxY - 200)); log("tab slides -300"); shot("5-deslizado")
    f = service.panel!.frame
    click(CGPoint(x: f.midX, y: f.maxY - 16)); log("tab click unfolds"); shot("6-aberto-de-novo")
    service.close(); wait(0.5); log("closed")
    service.show(URL(string: "https://www.youtube.com/")!); wait(10); log("reopened, size and place kept"); shot("7-youtube")
    service.load(URL(string: "http://127.0.0.1:8123/")!); wait(3)
    f = service.panel!.frame
    drag(CGPoint(x: f.maxX - 118, y: f.maxY - 16), CGPoint(x: NSScreen.screens[0].frame.midX + f.maxX - 118 - f.midX, y: f.maxY - 16)); log("open bar slides to center")
    service.toggleVideoOnly(); wait(1); log("video only \(service.videoOnly)"); shot("8-so-video")
    f = service.panel!.frame
    click(CGPoint(x: f.maxX - 118, y: f.maxY - 16), 2); log("double-click folds")
    exit(0)
}
#if MACUTILSSUITE_DEVELOPMENT
// A probe mode on its own would otherwise launch the whole app, and TCC kills
// that from a shell whose host app lacks a Bluetooth usage description. The
// commands above come first, so `--selftest` beside a probe mode runs the
// selftest, not the probe.
if NotchPresentationProbe.isRequested(by: CommandLine.arguments) {
    NotchPresentationProbe.runAndExit()
}
#endif

let app = NSApplication.shared
let delegate = AppDelegate()
delegate.configuredFeatureKeys = configuredFeatureKeys
app.delegate = delegate
app.run()
