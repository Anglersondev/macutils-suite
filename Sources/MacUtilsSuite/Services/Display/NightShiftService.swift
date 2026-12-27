// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import Combine
import ObjectiveC

/// Night Shift through CoreBrightness, the framework Control Center uses.
/// Loaded only when the feature is installed and something asks. macOS says
/// when it changes, so nothing here polls.
final class NightShiftService: ObservableObject {
    static let shared = NightShiftService()

    @Published private(set) var isOn = false
    /// 0 is the least warm Night Shift allows, 1 the warmest.
    @Published private(set) var strength = 0.5
    let isSupported: Bool

    private let client: NSObject?

    private init() {
        var made: NSObject?
        if let bundle = Bundle(path: "/System/Library/PrivateFrameworks/CoreBrightness.framework"),
           bundle.load(),
           let type = NSClassFromString("CBBlueLightClient") as? NSObject.Type {
            made = type.init()
        }
        client = made
        isSupported = made != nil && Self.classSupportsReduction()
        refresh()
        observeChanges()
    }

    /// The schedule and Control Center turn Night Shift on and off too. The
    /// menu bar icon stays on screen, so it has to hear about those.
    private func observeChanges() {
        guard let client, isSupported else { return }
        typealias SetBlock = @convention(c) (AnyObject, Selector, @escaping @convention(block) () -> Void) -> Void
        let selector = NSSelectorFromString("setStatusNotificationBlock:")
        guard client.responds(to: selector) else { return }
        let call = unsafeBitCast(client.method(for: selector), to: SetBlock.self)
        call(client, selector) { [weak self] in
            DispatchQueue.main.async { self?.refresh() }
        }
    }

    /// `+[CBBlueLightClient supportsBlueLightReduction]`, false when absent.
    private static func classSupportsReduction() -> Bool {
        guard let type = NSClassFromString("CBBlueLightClient") else { return false }
        let selector = NSSelectorFromString("supportsBlueLightReduction")
        guard let method = class_getClassMethod(type, selector) else { return true }
        typealias Call = @convention(c) (AnyClass, Selector) -> Bool
        let call = unsafeBitCast(method_getImplementation(method), to: Call.self)
        return call(type, selector)
    }

    /// Reads the current state; the panel and Settings call it on appear.
    func refresh() {
        guard let client, isSupported else { return }
        // The status struct starts with two BOOLs: active, then enabled.
        // A roomy zeroed buffer keeps a larger struct on newer systems safe.
        let status = UnsafeMutableRawPointer.allocate(byteCount: 256, alignment: 16)
        defer { status.deallocate() }
        status.initializeMemory(as: UInt8.self, repeating: 0, count: 256)
        typealias GetStatus = @convention(c) (AnyObject, Selector, UnsafeMutableRawPointer) -> Bool
        let statusSelector = NSSelectorFromString("getBlueLightStatus:")
        if client.responds(to: statusSelector) {
            let call = unsafeBitCast(client.method(for: statusSelector), to: GetStatus.self)
            if call(client, statusSelector, status) {
                let enabled = status.load(fromByteOffset: 1, as: Bool.self)
                if isOn != enabled { isOn = enabled }
            }
        }
        typealias GetStrength = @convention(c) (AnyObject, Selector, UnsafeMutablePointer<Float>) -> Bool
        let strengthSelector = NSSelectorFromString("getStrength:")
        if client.responds(to: strengthSelector) {
            var value: Float = 0
            let call = unsafeBitCast(client.method(for: strengthSelector), to: GetStrength.self)
            if call(client, strengthSelector, &value) {
                let clamped = min(max(Double(value), 0), 1)
                if abs(strength - clamped) > 0.001 { strength = clamped }
            }
        }
    }

    func setOn(_ on: Bool) {
        guard let client, isSupported else { return }
        typealias SetEnabled = @convention(c) (AnyObject, Selector, Bool) -> Bool
        let selector = NSSelectorFromString("setEnabled:")
        guard client.responds(to: selector) else { return }
        let call = unsafeBitCast(client.method(for: selector), to: SetEnabled.self)
        if call(client, selector, on) { isOn = on }
    }

    /// Commits only when the drag ends, like the system slider.
    func setStrength(_ value: Double, commit: Bool) {
        guard let client, isSupported else { return }
        typealias SetStrength = @convention(c) (AnyObject, Selector, Float, Bool) -> Bool
        let selector = NSSelectorFromString("setStrength:commit:")
        guard client.responds(to: selector) else { return }
        let clamped = min(max(value, 0), 1)
        let call = unsafeBitCast(client.method(for: selector), to: SetStrength.self)
        if call(client, selector, Float(clamped), commit) { strength = clamped }
        // Moving the slider is a request to see the warmth.
        if commit, !isOn { setOn(true) }
    }

    static func openScheduleSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.Displays-Settings.extension") {
            NSWorkspace.shared.open(url)
        }
    }
}
