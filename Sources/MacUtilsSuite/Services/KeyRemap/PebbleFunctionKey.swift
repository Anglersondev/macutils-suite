// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Carbon.HIToolbox
import CoreGraphics
import Foundation
import IOKit
import IOKit.hid

/// The Pebble K380s sends keyboard usage 0x44 (F11) for its desktop/F4
/// key without Fn. Match that report to the Quartz event so only this model
/// can use the F4 rule for that signal.
final class PebbleFunctionKey {
    static let source = Int64(kVK_F11)
    static let destination = Int64(kVK_F4)
    private static let usage = MouseHIDSupport.Usage(page: 7, usage: 0x44)

    private let lock = NSLock()
    private var correlation = MouseHIDSupport.Correlation()
    private var heldDevices: Set<UInt> = []
    private var enabled = false

    // Manager lifecycle lives on its serial queue.
    private let queue = DispatchQueue(label: "dev.anglerson.macutilssuite.pebble-f4", qos: .userInteractive)
    private var wanted = false
    private var manager: IOHIDManager?
    private var cancelling = false

    func setEnabled(_ enabled: Bool) {
        let changed = lock.withLock {
            guard self.enabled != enabled else { return false }
            self.enabled = enabled
            correlation = .init()
            heldDevices.removeAll()
            return true
        }
        guard changed else { return }
        queue.async { [self] in
            wanted = enabled
            if enabled {
                start()
            } else if let manager, !cancelling {
                cancelling = true
                IOHIDManagerCancel(manager)
            }
        }
    }

    func matches(_ event: CGEvent, down: Bool, repeat isRepeat: Bool) -> Bool {
        let time = MouseHIDSupport.Clock.eventNanoseconds(event.timestamp, nowTicks: mach_absolute_time())
        return lock.withLock {
            enabled && correlation.consume(.key(Self.source), pressed: down, isRepeat: isRepeat, time: time)
        }
    }

    private func start() {
        guard wanted, manager == nil else { return }
        let new = IOHIDManagerCreate(kCFAllocatorDefault, 0)
        IOHIDManagerSetDeviceMatching(new, [
            kIOHIDVendorIDKey: 0x046d, kIOHIDProductIDKey: 0xb377,
            kIOHIDPrimaryUsagePageKey: 1, kIOHIDPrimaryUsageKey: 6,
        ] as CFDictionary)
        IOHIDManagerSetInputValueMatching(new, [
            kIOHIDElementUsagePageKey: Int(Self.usage.page),
            kIOHIDElementUsageKey: Int(Self.usage.usage),
        ] as CFDictionary)
        let context = Unmanaged.passUnretained(self).toOpaque()
        IOHIDManagerRegisterInputValueCallback(new, { context, result, _, value in
            guard let context, result == kIOReturnSuccess else { return }
            Unmanaged<PebbleFunctionKey>.fromOpaque(context).takeUnretainedValue().record(value)
        }, context)
        IOHIDManagerRegisterDeviceRemovalCallback(new, { context, _, _, device in
            guard let context else { return }
            Unmanaged<PebbleFunctionKey>.fromOpaque(context).takeUnretainedValue().removed(device)
        }, context)
        IOHIDManagerSetDispatchQueue(new, queue)
        IOHIDManagerSetCancelHandler(new) { [self] in
            guard let manager else { return }
            IOHIDManagerClose(manager, 0)
            self.manager = nil
            cancelling = false
            if wanted { start() }
        }
        manager = new
        let result = IOHIDManagerOpen(new, 0)
        IOHIDManagerActivate(new)
        if result != kIOReturnSuccess {
            lock.withLock { enabled = false }
            wanted = false
            cancelling = true
            IOHIDManagerCancel(new)
        }
    }

    private func record(_ value: IOHIDValue) {
        let element = IOHIDValueGetElement(value)
        guard IOHIDElementGetUsagePage(element) == Self.usage.page,
              IOHIDElementGetUsage(element) == Self.usage.usage
        else { return }
        let device = CFHash(IOHIDElementGetDevice(element))
        let pressed = IOHIDValueGetIntegerValue(value) != 0
        let time = MouseHIDSupport.Clock.nanoseconds(fromTicks: IOHIDValueGetTimeStamp(value))
        lock.withLock {
            guard enabled, heldDevices.contains(device) != pressed else { return }
            if pressed { heldDevices.insert(device) } else { heldDevices.remove(device) }
            correlation.record(Self.usage, pressed: pressed, time: time)
        }
    }

    private func removed(_ device: IOHIDDevice) {
        lock.withLock {
            if heldDevices.remove(CFHash(device)) != nil {
                correlation.forget(Self.usage)
            }
        }
    }
}
