// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Carbon.HIToolbox
import CoreGraphics
import Foundation
import IOKit
import IOKit.hid

/// Logitech icon keys can be keyboard, Consumer, or vendor Consumer inputs.
final class LogitechSpecialKeys {
    static let pebbleDesktopQuartz = Int64(kVK_F11)
    static let pebbleDesktopKey = Int64(kVK_F4)
    static let pebbleSearchKey = Int64(kVK_F5)
    static let pebbleSearchUsage = MouseHIDSupport.Usage(page: MouseHIDSupport.consumerPage, usage: 0x221)
    static let swipeEventType: UInt32 = 31
    private static let pebbleDesktopUsage = MouseHIDSupport.Usage(page: 7, usage: 0x44)
    private static let pebbleProductID = 0xB377
    private static let replayMarker: Int64 = 0x4D55534C // MUSL

    /// Called off the main thread. True when capture or a rule handles this signal.
    var onSpecialPress: ((MouseHIDSupport.Usage, Bool) -> Bool)?

    private let lock = NSLock()
    private var correlation = MouseHIDSupport.Correlation()
    private var pebbleDevices: Set<UInt> = []
    private var enabled = false

    // Manager and callback state live on this serial queue.
    private let queue = DispatchQueue(label: "dev.anglerson.macutilssuite.logitech-keys", qos: .userInteractive)
    private var wanted = false
    private var manager: IOHIDManager?
    private var cancelling = false
    private var held: [UInt: Set<MouseHIDSupport.Usage>] = [:]

    func setEnabled(_ enabled: Bool) {
        let changed = lock.withLock {
            guard self.enabled != enabled else { return false }
            self.enabled = enabled
            if !enabled {
                correlation = .init()
                pebbleDevices.removeAll()
            }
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

    func desktopMatches(_ event: CGEvent, down: Bool, repeating: Bool) -> Bool {
        matches(.key(Self.pebbleDesktopQuartz), event: event, down: down, repeating: repeating)
    }

    func swallowsSwipe(_ event: CGEvent) -> Bool {
        matches(.swipe, event: event, down: true, repeating: false)
    }

    private func matches(_ signal: MouseHIDSupport.Signal, event: CGEvent, down: Bool, repeating: Bool) -> Bool {
        let time = MouseHIDSupport.Clock.eventNanoseconds(event.timestamp, nowTicks: mach_absolute_time())
        return lock.withLock {
            enabled && correlation.consume(signal, pressed: down, isRepeat: repeating, time: time)
        }
    }

    static func isReplayed(_ event: CGEvent) -> Bool {
        event.getIntegerValueField(.eventSourceUserData) == replayMarker
    }

    /// The two delivery paths may arrive in either order. Hold only candidate
    /// F11 events off the tap thread while the Pebble is connected.
    func deferDesktopCandidate(_ event: CGEvent, resolve: @escaping (CGEvent) -> CGEvent?) -> Bool {
        guard lock.withLock({ enabled && !pebbleDevices.isEmpty }),
              let copy = event.copy() else { return false }
        queue.asyncAfter(deadline: .now() + .milliseconds(12)) {
            guard let resolved = resolve(copy) else { return }
            resolved.setIntegerValueField(.eventSourceUserData, value: Self.replayMarker)
            resolved.post(tap: .cghidEventTap)
        }
        return true
    }

    private func start() {
        guard wanted, manager == nil else { return }
        let new = IOHIDManagerCreate(kCFAllocatorDefault, 0)
        let matching = [(1, 6), (1, 7), (12, 1)].map { page, usage in
            [kIOHIDVendorIDKey: 0x046D, kIOHIDDeviceUsagePageKey: page, kIOHIDDeviceUsageKey: usage]
        }
        IOHIDManagerSetDeviceMatchingMultiple(new, matching as CFArray)
        IOHIDManagerSetInputValueMatchingMultiple(new, [
            [kIOHIDElementUsagePageKey: Int(Self.pebbleDesktopUsage.page),
             kIOHIDElementUsageKey: Int(Self.pebbleDesktopUsage.usage)],
            [kIOHIDElementUsagePageKey: Int(MouseHIDSupport.consumerPage)],
            [kIOHIDElementUsagePageKey: Int(KeyRemapSource.vendorConsumerPage)],
        ] as CFArray)
        let context = Unmanaged.passUnretained(self).toOpaque()
        IOHIDManagerRegisterDeviceMatchingCallback(new, { context, result, _, device in
            guard let context, result == kIOReturnSuccess else { return }
            Unmanaged<LogitechSpecialKeys>.fromOpaque(context).takeUnretainedValue().added(device)
        }, context)
        IOHIDManagerRegisterInputValueCallback(new, { context, result, _, value in
            guard let context, result == kIOReturnSuccess else { return }
            Unmanaged<LogitechSpecialKeys>.fromOpaque(context).takeUnretainedValue().record(value)
        }, context)
        IOHIDManagerRegisterDeviceRemovalCallback(new, { context, _, _, device in
            guard let context else { return }
            Unmanaged<LogitechSpecialKeys>.fromOpaque(context).takeUnretainedValue().removed(device)
        }, context)
        IOHIDManagerSetDispatchQueue(new, queue)
        IOHIDManagerSetCancelHandler(new) { [self] in
            guard let manager else { return }
            IOHIDManagerClose(manager, 0)
            self.manager = nil
            cancelling = false
            held.removeAll()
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

    private func added(_ device: IOHIDDevice) {
        guard isPebble(device) else { return }
        lock.withLock {
            if enabled { _ = pebbleDevices.insert(CFHash(device)) }
        }
    }

    private func isPebble(_ device: IOHIDDevice) -> Bool {
        IOHIDDeviceGetProperty(device, kIOHIDProductIDKey as CFString) as? Int == Self.pebbleProductID
    }

    private func record(_ value: IOHIDValue) {
        guard lock.withLock({ enabled }) else { return }
        let element = IOHIDValueGetElement(value)
        let usage = MouseHIDSupport.Usage(page: IOHIDElementGetUsagePage(element), usage: IOHIDElementGetUsage(element))
        let device = IOHIDElementGetDevice(element)
        let id = CFHash(device)
        let pressed = IOHIDValueGetIntegerValue(value) != 0
        let pebble = isPebble(device)
        let isDesktop = pebble && usage == Self.pebbleDesktopUsage
        guard !IOHIDDeviceConformsTo(device, 1, 2), !IOHIDDeviceConformsTo(device, 1, 1),
              isDesktop || KeyRemapSource.isSpecialHIDUsage(usage),
              (held[id]?.contains(usage) ?? false) != pressed else { return }
        if pressed {
            held[id, default: []].insert(usage)
        } else {
            held[id]?.remove(usage)
            if held[id]?.isEmpty == true { held[id] = nil }
        }
        let time = MouseHIDSupport.Clock.nanoseconds(fromTicks: IOHIDValueGetTimeStamp(value))
        if isDesktop {
            lock.withLock { correlation.record(usage, pressed: pressed, time: time) }
        } else if pressed, onSpecialPress?(usage, pebble) == true,
                  MouseHIDSupport.signal(for: usage, pressed: true) == .swipe {
            lock.withLock { correlation.record(usage, pressed: true, time: time) }
        }
    }

    private func removed(_ device: IOHIDDevice) {
        let id = CFHash(device)
        let keys = held.removeValue(forKey: id)
        lock.withLock {
            pebbleDevices.remove(id)
            if keys?.contains(Self.pebbleDesktopUsage) == true {
                correlation.forget(Self.pebbleDesktopUsage)
            }
        }
    }
}
