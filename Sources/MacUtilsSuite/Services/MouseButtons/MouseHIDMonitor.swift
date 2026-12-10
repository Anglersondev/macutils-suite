// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import CoreGraphics
import Foundation
import IOKit
import IOKit.hid

/// Reads the keyboard and Consumer usages connected mice send, on its own
/// serial queue, and remembers them just long enough to recognise the key
/// press macOS makes out of each.
///
/// Cost: IOKit only delivers the two usage pages a side button can hide in.
/// Movement and the wheel (hundreds of values a second on a 1000 Hz mouse)
/// never reach the app. Nothing is open at all while no such button has a
/// shortcut and Settings is not asking for one. Requires Input Monitoring.
final class MouseHIDMonitor {
    typealias Usage = MouseHIDSupport.Usage

    /// Main thread: a button of a mouse went down or came up.
    var onInput: ((Usage, Bool) -> Void)?
    /// Main thread: the result of opening the devices, nil once closed.
    var onOpenResult: ((IOReturn?) -> Void)?

    // Guarded by `lock`: the event tap reads these on the main thread.
    private let lock = NSLock()
    private var mapped: Set<Usage> = []
    private var learning = false
    private var correlation = MouseHIDSupport.Correlation()
    /// Presses handed back to the app; their release is not ours either.
    private var withdrawn: Set<Usage> = []

    // Owned by the HID queue.
    private let queue = DispatchQueue(label: "dev.anglerson.macutilssuite.mouse-hid", qos: .userInitiated)
    private var available = false
    private var cancelling = false
    private var restartAfterCancel = false
    /// Keyed by the CFHash of the IOHIDDevice, which is what a value carries.
    private var devices: Set<UInt> = []
    private var held: [UInt: Set<Usage>] = [:]
    private var manager: IOHIDManager?

    func setAvailable(_ on: Bool) {
        queue.async { [self] in
            available = on
            if on {
                if cancelling { restartAfterCancel = true } else { start() }
            } else {
                restartAfterCancel = false
                cancel()
            }
        }
    }

    func setMapped(_ usages: Set<Usage>) {
        lock.lock()
        mapped = usages
        lock.unlock()
    }

    func setLearning(_ on: Bool) {
        lock.lock()
        learning = on
        lock.unlock()
    }

    /// Gives a press back: its key event, if it has not arrived yet, and its
    /// release pass to the app untouched.
    func withdrawPress(of usage: Usage) {
        lock.lock()
        correlation.withdrawPress(of: usage)
        withdrawn.insert(usage)
        lock.unlock()
    }

    /// The event passes untouched unless a matching report was already seen.
    func shouldSuppress(_ type: CGEventType, _ event: CGEvent) -> Bool {
        let signal: MouseHIDSupport.Signal
        let pressed: Bool
        var isRepeat = false
        switch type {
        case .keyDown, .keyUp:
            signal = .key(event.getIntegerValueField(.keyboardEventKeycode))
            pressed = type == .keyDown
            isRepeat = pressed && event.getIntegerValueField(.keyboardEventAutorepeat) != 0
        default:
            switch type.rawValue {
            case 14:
                guard let media = Self.mediaKey(event) else { return false }
                signal = .media(media.code)
                pressed = media.pressed
                isRepeat = media.isRepeat
            case 31:
                signal = .swipe
                pressed = true
            default:
                return false
            }
        }
        let time = MouseHIDSupport.Clock.eventNanoseconds(event.timestamp, nowTicks: mach_absolute_time())
        lock.lock()
        defer { lock.unlock() }
        return correlation.consume(signal, pressed: pressed, isRepeat: isRepeat, time: time)
    }

    /// Media keys arrive as system-defined events of subtype 8, with the key
    /// and its state packed into data1.
    private static func mediaKey(_ event: CGEvent) -> (code: Int, pressed: Bool, isRepeat: Bool)? {
        guard let ns = NSEvent(cgEvent: event), ns.subtype.rawValue == 8 else { return nil }
        let state = (ns.data1 & 0xFF00) >> 8
        guard state == 0x0A || state == 0x0B else { return nil }
        return ((ns.data1 & 0xFFFF_0000) >> 16, state == 0x0A, ns.data1 & 0x1 != 0)
    }

    // MARK: - Manager lifecycle (HID queue)

    private func cancel() {
        guard let manager, !cancelling else { return }
        cancelling = true
        IOHIDManagerCancel(manager)
    }

    private func start() {
        guard available, manager == nil else { return }
        let created = IOHIDManagerCreate(kCFAllocatorDefault, IOOptionBits(kIOHIDOptionsTypeNone))
        let matching: [[String: Int]] = [
            [kIOHIDDeviceUsagePageKey: kHIDPage_GenericDesktop, kIOHIDDeviceUsageKey: kHIDUsage_GD_Mouse],
            [kIOHIDDeviceUsagePageKey: kHIDPage_GenericDesktop, kIOHIDDeviceUsageKey: kHIDUsage_GD_Pointer],
        ]
        IOHIDManagerSetDeviceMatchingMultiple(created, matching as CFArray)
        // Only what can be a disguised button. Real buttons arrive as clicks.
        let values: [[String: Int]] = [
            [kIOHIDElementUsagePageKey: kHIDPage_Consumer],
            [kIOHIDElementUsagePageKey: kHIDPage_KeyboardOrKeypad],
        ]
        IOHIDManagerSetInputValueMatchingMultiple(created, values as CFArray)

        let context = Unmanaged.passUnretained(self).toOpaque()
        IOHIDManagerRegisterDeviceMatchingCallback(created, { context, result, _, device in
            guard result == kIOReturnSuccess, let context else { return }
            Unmanaged<MouseHIDMonitor>.fromOpaque(context).takeUnretainedValue().added(device)
        }, context)
        IOHIDManagerRegisterDeviceRemovalCallback(created, { context, _, _, device in
            guard let context else { return }
            Unmanaged<MouseHIDMonitor>.fromOpaque(context).takeUnretainedValue().removed(device)
        }, context)
        IOHIDManagerRegisterInputValueCallback(created, { context, result, _, value in
            guard result == kIOReturnSuccess, let context else { return }
            Unmanaged<MouseHIDMonitor>.fromOpaque(context).takeUnretainedValue().input(value)
        }, context)

        IOHIDManagerSetDispatchQueue(created, queue)
        IOHIDManagerSetCancelHandler(created) { [self] in
            guard let manager else { return }
            IOHIDManagerClose(manager, IOOptionBits(kIOHIDOptionsTypeNone))
            self.manager = nil
            cancelling = false
            held.removeAll()
            devices.removeAll()
            lock.lock()
            correlation = MouseHIDSupport.Correlation()
            withdrawn.removeAll()
            lock.unlock()
            if !available { publishOpenResult(nil) }
            if restartAfterCancel {
                restartAfterCancel = false
                start()
            }
        }
        manager = created
        let result = IOHIDManagerOpen(created, IOOptionBits(kIOHIDOptionsTypeNone))
        IOHIDManagerActivate(created)
        if result != kIOReturnSuccess { cancel() }
        publishOpenResult(result)
    }

    private func publishOpenResult(_ result: IOReturn?) {
        DispatchQueue.main.async { [weak self] in self?.onOpenResult?(result) }
    }

    // MARK: - HID callbacks (HID queue)

    private func added(_ device: IOHIDDevice) {
        // The built-in trackpad is a pointer too, and it has no side buttons.
        guard (IOHIDDeviceGetProperty(device, "Built-In" as CFString) as? Bool) != true else { return }
        devices.insert(CFHash(device))
    }

    private func removed(_ device: IOHIDDevice) {
        let key = CFHash(device)
        guard devices.remove(key) != nil else { return }
        guard let usages = held.removeValue(forKey: key) else { return }
        lock.lock()
        for usage in usages { correlation.forget(usage) }
        lock.unlock()
    }

    private func input(_ value: IOHIDValue) {
        let element = IOHIDValueGetElement(value)
        let page = IOHIDElementGetUsagePage(element)
        guard page == MouseHIDSupport.keyboardPage || page == MouseHIDSupport.consumerPage else { return }
        let key = CFHash(IOHIDElementGetDevice(element))
        guard devices.contains(key) else { return }
        let usage = Usage(page: page, usage: IOHIDElementGetUsage(element))
        guard MouseHIDSupport.isValid(usage) else { return }
        let pressed = IOHIDValueGetIntegerValue(value) != 0

        let wasHeld = held[key]?.contains(usage) ?? false
        guard pressed != wasHeld else { return }

        lock.lock()
        if pressed && !learning && !mapped.contains(usage) {
            // A key this mouse sends that nobody asked about stays a key.
            lock.unlock()
            return
        }
        let handedBack = !pressed && withdrawn.remove(usage) != nil
        if !handedBack {
            let time = MouseHIDSupport.Clock.nanoseconds(fromTicks: IOHIDValueGetTimeStamp(value))
            correlation.record(usage, pressed: pressed, time: time)
        }
        lock.unlock()

        if pressed {
            let alreadyHeld = held.values.contains { $0.contains(usage) }
            held[key, default: []].insert(usage)
            guard !alreadyHeld else { return }
        } else {
            held[key]?.remove(usage)
            if held[key]?.isEmpty == true { held[key] = nil }
            guard !held.values.contains(where: { $0.contains(usage) }) else { return }
        }
        guard !handedBack else { return }
        DispatchQueue.main.async { [weak self] in self?.onInput?(usage, pressed) }
    }
}
