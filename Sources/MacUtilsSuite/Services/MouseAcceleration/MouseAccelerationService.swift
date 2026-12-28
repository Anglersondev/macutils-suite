// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint
// Modifications Copyright (C) 2026 Anglerson

import AppKit
import Foundation
import HIDEventSystem

/// Applies macOS's per-device linear pointer mode to ordinary mouse devices.
/// Trackpads are deliberately excluded.
final class MouseAccelerationService {
    static let shared = MouseAccelerationService()

    private let defaults = UserDefaults.standard
    private var client: IOHIDEventSystemClient?
    private var hidManager: IOHIDManager?
    private var reapplySchedule = MouseAccelerationReapplySchedule()
    private var reapplyWork: DispatchWorkItem?
    private var speedWork: DispatchWorkItem?
    /// The speed the mice were last set to, to tell our value from a new one.
    private var appliedSpeed: Double?
    private var recoveryGuard: MouseAccelerationGuard.Handle?
    private var lifecycleObservers: [NSObjectProtocol] = []
    private var sessionIsActive = false
    private var systemIsAwake = true

    private init() {}

    static func recoverPendingAtLaunch() {
        guard MouseAccelerationRecovery.hasPendingEntries() else { return }
        _ = shared.pauseAndRestore()
    }

    func syncWithPreferences() {
        guard featureWanted else {
            stop()
            return
        }
        installLifecycleObservers()
        startIfAllowed()
    }

    /// Follows the speed slider while it moves. Only the newest value counts,
    /// so a drag costs a few writes instead of one per pixel.
    func speedChanged() {
        guard client != nil, speedWork == nil else { return }
        let work = DispatchWorkItem { [weak self] in
            guard let self else { return }
            self.speedWork = nil
            guard self.client != nil, self.featureWanted else { return }
            self.applyLinearMode()
        }
        speedWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05, execute: work)
    }

    /// Restores every value owned by this feature before its process goes away.
    @discardableResult
    func stop() -> Bool {
        removeLifecycleObservers()
        return pauseAndRestore()
    }

    private var featureWanted: Bool {
        AppFeature.mouseAcceleration.isAvailable
            && defaults.bool(forKey: DefaultsKey.mouseAccelerationDisabled)
    }

    private func startIfAllowed() {
        guard featureWanted, sessionIsActive, systemIsAwake else {
            pauseAndRestore()
            return
        }
        start()
    }

    private func start() {
        if client != nil {
            applyLinearMode()
            return
        }
        let client = IOHIDEventSystemClientCreateSimpleClient(kCFAllocatorDefault)
        _ = MouseAccelerationRecovery.restorePending(using: client)
        self.client = client
        startDeviceObservation()
        applyLinearMode()
        scheduleDeviceReapplication()
    }

    @discardableResult
    private func pauseAndRestore() -> Bool {
        stopDeviceObservation()
        speedWork?.cancel()
        speedWork = nil
        appliedSpeed = nil
        if let client {
            _ = MouseAccelerationRecovery.restorePending(using: client)
        } else if MouseAccelerationRecovery.hasPendingEntries() {
            _ = MouseAccelerationRecovery.restorePending()
        }
        client = nil
        if let recoveryGuard {
            _ = recoveryGuard.stop()
            self.recoveryGuard = nil
        }
        let hasPendingRecovery = MouseAccelerationRecovery.hasPendingEntries()
        if hasPendingRecovery {
            recoveryGuard = MouseAccelerationGuard.start()
        }
        return !hasPendingRecovery
    }

    private func applyLinearMode() {
        guard let client,
              let services = MouseAccelerationRecovery.services(using: client),
              var journal = MouseAccelerationRecovery.journalForMutation() else {
            return
        }

        // Without linear scaling the pointer still loses its acceleration and
        // only the chosen speed is left out.
        let wanted = MouseAccelerationSupport.sanitizedSpeed(
            defaults.double(forKey: DefaultsKey.mouseLinearSpeed))
        let usesSpeed = wanted != MouseAccelerationSupport.defaultSpeed
            && ensureRecoveryGuard()
            && MouseAccelerationRecovery.enableLinearScaling(in: &journal)
        let speed = usesSpeed ? wanted : MouseAccelerationSupport.defaultSpeed

        for service in services where MouseAccelerationRecovery.isMouse(service) {
            guard let id = MouseAccelerationRecovery.registryID(of: service),
                  let identity = MouseAccelerationRecovery.identity(of: service) else { continue }

            // Its own switch leaves no room for a speed, so hand it back first.
            if usesSpeed, let old = journal.entry(registryID: id, identity: identity),
               old.key == MouseAccelerationSupport.linearScalingKey {
                guard MouseAccelerationRecovery.restore(old, on: service),
                      MouseAccelerationRecovery.remove(registryID: id, from: &journal) else { continue }
            }

            var entry: MouseAccelerationRecoveryEntry
            if let existing = journal.entry(registryID: id, identity: identity) {
                entry = existing
            } else {
                let unresolvedIdentity = identity.canMatchAcrossRegistryIDs
                    && journal.entries.contains { $0.identity.matches(identity) }
                guard !journal.entries.contains(where: { $0.registryID == id }),
                      !unresolvedIdentity,
                      ensureRecoveryGuard(),
                      let captured = MouseAccelerationRecovery.captureEntry(
                          for: service,
                          registryID: id,
                          identity: identity,
                          forSpeed: usesSpeed
                      ),
                      MouseAccelerationRecovery.record(captured, in: &journal) else {
                    continue
                }
                entry = captured
            }

            guard ensureRecoveryGuard() else {
                pauseAndRestore()
                return
            }
            if let appliedSpeed,
               let live = MouseAccelerationRecovery.liveValue(for: entry, on: service),
               let newer = MouseAccelerationSupport.newerOriginal(
                   live: live,
                   applied: MouseAccelerationSupport.targetValue(
                       for: entry.key, originalIsBoolean: entry.original.isBoolean, speed: appliedSpeed),
                   original: entry.original) {
                entry.original = newer
                _ = MouseAccelerationRecovery.record(entry, in: &journal)
            }
            guard MouseAccelerationRecovery.applyTarget(for: entry, speed: speed, to: service) else {
                if MouseAccelerationRecovery.restore(entry, on: service) {
                    _ = MouseAccelerationRecovery.remove(registryID: id, from: &journal)
                }
                continue
            }
        }

        if !usesSpeed { MouseAccelerationRecovery.restoreLinearScaling(in: &journal) }
        appliedSpeed = speed

        if journal.isEmpty, let recoveryGuard {
            _ = recoveryGuard.stop()
            self.recoveryGuard = nil
        }
    }

    private func ensureRecoveryGuard() -> Bool {
        if recoveryGuard != nil { return true }
        recoveryGuard = MouseAccelerationGuard.start()
        return recoveryGuard != nil
    }

    // MARK: - Device lifecycle

    private static let deviceChanged: IOHIDDeviceCallback = { context, _, _, _ in
        guard let context else { return }
        let service = Unmanaged<MouseAccelerationService>.fromOpaque(context).takeUnretainedValue()
        service.scheduleDeviceReapplication()
    }

    private func scheduleDeviceReapplication() {
        guard client != nil, featureWanted, sessionIsActive, systemIsAwake else { return }
        reapplyWork?.cancel()
        scheduleDeviceReapplication(for: reapplySchedule.restart())
    }

    private func scheduleDeviceReapplication(for token: UUID) {
        guard let delay = reapplySchedule.nextDelay(for: token) else { return }
        let work = DispatchWorkItem { [weak self] in
            guard let self, self.reapplySchedule.isCurrent(token) else { return }
            self.reapplyWork = nil
            guard self.client != nil, self.featureWanted,
                  self.sessionIsActive, self.systemIsAwake else { return }
            // Physical-device callbacks can precede the event-system service, and
            // its initial settings can arrive later still. Read a fresh service list.
            let client = IOHIDEventSystemClientCreateSimpleClient(kCFAllocatorDefault)
            self.client = client
            _ = MouseAccelerationRecovery.restorePending(using: client,
                                                          preservingConnectedEntries: true)
            self.applyLinearMode()
            self.scheduleDeviceReapplication(for: token)
        }
        reapplyWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: work)
    }

    private func startDeviceObservation() {
        guard hidManager == nil else { return }
        let manager = IOHIDManagerCreate(kCFAllocatorDefault, IOOptionBits(kIOHIDOptionsTypeNone))
        let match: [String: Any] = [
            kIOHIDDeviceUsagePageKey as String: kHIDPage_GenericDesktop,
            kIOHIDDeviceUsageKey as String: kHIDUsage_GD_Mouse,
        ]
        IOHIDManagerSetDeviceMatching(manager, match as CFDictionary)
        let context = Unmanaged.passUnretained(self).toOpaque()
        IOHIDManagerRegisterDeviceMatchingCallback(manager, Self.deviceChanged, context)
        IOHIDManagerRegisterDeviceRemovalCallback(manager, Self.deviceChanged, context)
        IOHIDManagerScheduleWithRunLoop(manager,
                                        CFRunLoopGetMain(),
                                        CFRunLoopMode.commonModes.rawValue)
        guard IOHIDManagerOpen(manager, IOOptionBits(kIOHIDOptionsTypeNone)) == kIOReturnSuccess else {
            IOHIDManagerUnscheduleFromRunLoop(manager,
                                              CFRunLoopGetMain(),
                                              CFRunLoopMode.commonModes.rawValue)
            return
        }
        hidManager = manager
    }

    private func stopDeviceObservation() {
        reapplyWork?.cancel()
        reapplyWork = nil
        reapplySchedule.cancel()
        guard let manager = hidManager else { return }
        IOHIDManagerUnscheduleFromRunLoop(manager,
                                          CFRunLoopGetMain(),
                                          CFRunLoopMode.commonModes.rawValue)
        IOHIDManagerClose(manager, IOOptionBits(kIOHIDOptionsTypeNone))
        hidManager = nil
    }

    // MARK: - Session and sleep lifecycle

    private func installLifecycleObservers() {
        guard lifecycleObservers.isEmpty else { return }
        let center = NSWorkspace.shared.notificationCenter
        lifecycleObservers = [
            center.addObserver(forName: NSWorkspace.sessionDidResignActiveNotification,
                               object: nil, queue: .main) { [weak self] _ in
                self?.sessionIsActive = false
                self?.pauseAndRestore()
            },
            center.addObserver(forName: NSWorkspace.sessionDidBecomeActiveNotification,
                               object: nil, queue: .main) { [weak self] _ in
                self?.sessionIsActive = true
                self?.startIfAllowed()
            },
            center.addObserver(forName: NSWorkspace.willSleepNotification,
                               object: nil, queue: .main) { [weak self] _ in
                self?.systemIsAwake = false
                self?.pauseAndRestore()
            },
            center.addObserver(forName: NSWorkspace.didWakeNotification,
                               object: nil, queue: .main) { [weak self] _ in
                self?.systemIsAwake = true
                self?.startIfAllowed()
            },
            // Moving the tracking speed in System Settings turns acceleration
            // back on for every mouse, and nothing announces it.
            center.addObserver(forName: NSWorkspace.didDeactivateApplicationNotification,
                               object: nil, queue: .main) { [weak self] note in
                let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
                guard app?.bundleIdentifier == "com.apple.systempreferences" else { return }
                self?.scheduleDeviceReapplication()
            },
        ]
        sessionIsActive = Self.currentSessionIsActive()
    }

    private func removeLifecycleObservers() {
        let center = NSWorkspace.shared.notificationCenter
        for observer in lifecycleObservers { center.removeObserver(observer) }
        lifecycleObservers = []
    }

    private static func currentSessionIsActive() -> Bool {
        SessionActivitySupport.isOnConsole(
            CGSessionCopyCurrentDictionary() as? [String: Any])
    }
}
