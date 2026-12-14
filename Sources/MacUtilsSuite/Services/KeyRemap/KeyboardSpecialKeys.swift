// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import CoreGraphics
import Foundation
import IOKit
import IOKit.hid

/// Reads the action-key pages that sit alongside a keyboard's Quartz events.
/// Typing and standard media controls are handled by the Quartz recorder.
final class KeyboardSpecialKeys {
    static let swipeEventType: UInt32 = 31

    /// Called off the main thread. True when capture or a rule handles this signal.
    var onSpecialPress: ((MouseHIDSupport.Usage) -> Bool)?

    private let lock = NSLock()
    private var correlation = MouseHIDSupport.Correlation()
    private var enabled = false

    // Manager and callback state live on this serial queue.
    private let queue = DispatchQueue(label: "dev.anglerson.macutilssuite.keyboard-action-keys", qos: .userInteractive)
    private var wanted = false
    private var manager: IOHIDManager?
    private var cancelling = false
    private var held = KeyRemapSupport.HeldHIDKeys()

    func setEnabled(_ enabled: Bool) {
        let changed = lock.withLock {
            guard self.enabled != enabled else { return false }
            self.enabled = enabled
            if !enabled { correlation = .init() }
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

    func swallowsSwipe(_ event: CGEvent) -> Bool {
        let time = MouseHIDSupport.Clock.eventNanoseconds(event.timestamp, nowTicks: mach_absolute_time())
        return lock.withLock { enabled && correlation.consume(.swipe, pressed: true, time: time) }
    }

    private func start() {
        guard wanted, manager == nil else { return }
        let new = IOHIDManagerCreate(kCFAllocatorDefault, 0)
        let matching = [(1, 6), (1, 7), (12, 1)].map { page, usage in
            [kIOHIDDeviceUsagePageKey: page, kIOHIDDeviceUsageKey: usage]
        }
        IOHIDManagerSetDeviceMatchingMultiple(new, matching as CFArray)
        IOHIDManagerSetInputValueMatchingMultiple(new, [
            [kIOHIDElementUsagePageKey: Int(MouseHIDSupport.consumerPage)],
            [kIOHIDElementUsagePageKey: Int(KeyRemapSource.vendorConsumerPage)],
        ] as CFArray)
        let context = Unmanaged.passUnretained(self).toOpaque()
        IOHIDManagerRegisterInputValueCallback(new, { context, result, _, value in
            guard let context, result == kIOReturnSuccess else { return }
            Unmanaged<KeyboardSpecialKeys>.fromOpaque(context).takeUnretainedValue().record(value)
        }, context)
        IOHIDManagerRegisterDeviceRemovalCallback(new, { context, _, _, device in
            guard let context else { return }
            Unmanaged<KeyboardSpecialKeys>.fromOpaque(context).takeUnretainedValue().removed(device)
        }, context)
        IOHIDManagerSetDispatchQueue(new, queue)
        IOHIDManagerSetCancelHandler(new) { [self] in
            guard let manager else { return }
            IOHIDManagerClose(manager, 0)
            self.manager = nil
            cancelling = false
            held = .init()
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
        guard lock.withLock({ enabled }) else { return }
        let element = IOHIDValueGetElement(value)
        let usage = MouseHIDSupport.Usage(page: IOHIDElementGetUsagePage(element), usage: IOHIDElementGetUsage(element))
        guard KeyRemapSource.isSpecialHIDUsage(usage) else { return }

        let device = IOHIDElementGetDevice(element)
        // Composite mice can expose Consumer controls in a keyboard collection.
        guard !IOHIDDeviceConformsTo(device, 1, 2), !IOHIDDeviceConformsTo(device, 1, 1) else { return }
        let pressed = IOHIDValueGetIntegerValue(value) != 0
        guard held.update(device: CFHash(device), usage: usage, pressed: pressed),
              onSpecialPress?(usage) == true,
              MouseHIDSupport.signal(for: usage, pressed: true) == .swipe else { return }

        let time = MouseHIDSupport.Clock.nanoseconds(fromTicks: IOHIDValueGetTimeStamp(value))
        lock.withLock { correlation.record(usage, pressed: true, time: time) }
    }

    private func removed(_ device: IOHIDDevice) {
        held.remove(device: CFHash(device))
    }
}
