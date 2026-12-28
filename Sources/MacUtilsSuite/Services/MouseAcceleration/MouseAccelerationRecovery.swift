// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint
// Modifications Copyright (C) 2026 Anglerson

import Darwin
import Foundation
import HIDEventSystem
import IOKit.hidsystem

/// macOS's own switch for a pointer without acceleration. It is one value for
/// every mouse, and only the system parameter reaches them: the same key set on
/// a single device is ignored.
enum MouseLinearScaling {
    static let isSupported = read() != nil

    static func read() -> MouseAccelerationStoredValue? {
        withHandle { read($0) }
    }

    /// The tracking speed macOS hands to every mouse that connects.
    static func systemAcceleration() -> MouseAccelerationStoredValue? {
        withHandle { read($0, key: MouseAccelerationSupport.mouseAccelerationKey) }
    }

    /// Always writes, even when the value already matches: a mouse that just
    /// connected starts from the saved preference, not from this parameter.
    static func write(_ value: MouseAccelerationStoredValue) -> Bool {
        withHandle { handle -> Bool? in
            let stored: CFTypeRef = value.isBoolean
                ? (value.rawValue == 0 ? kCFBooleanFalse : kCFBooleanTrue)
                : value.rawValue as CFNumber
            let key = MouseAccelerationSupport.linearScalingKey as CFString
            guard IOHIDSetCFTypeParameter(handle, key, stored) == KERN_SUCCESS else { return false }
            return read(handle)?.rawValue == value.rawValue
        } ?? false
    }

    private static func withHandle<T>(_ body: (NXEventHandle) -> T?) -> T? {
        let handle = NXOpenEventStatus()
        guard handle != 0 else { return nil }
        defer { NXCloseEventStatus(handle) }
        return body(handle)
    }

    private static func read(_ handle: NXEventHandle,
                             key: String = MouseAccelerationSupport.linearScalingKey) -> MouseAccelerationStoredValue? {
        var value: Unmanaged<CFTypeRef>?
        guard IOHIDCopyCFTypeParameter(handle, key as CFString, &value) == KERN_SUCCESS,
              let stored = value?.takeRetainedValue(),
              let number = stored as? NSNumber else { return nil }
        return MouseAccelerationStoredValue(rawValue: number.int64Value,
                                            isBoolean: CFGetTypeID(stored) == CFBooleanGetTypeID())
    }
}

enum MouseAccelerationRecovery {
    private static let journalName = "MouseAccelerationRecovery.json"

    static func restorePending() -> Bool {
        guard let journal = loadJournal() else { return false }
        guard !journal.isEmpty else { return true }
        let client = IOHIDEventSystemClientCreateSimpleClient(kCFAllocatorDefault)
        return restorePending(using: client)
    }

    static func restorePending(using client: IOHIDEventSystemClient,
                               preservingConnectedEntries: Bool = false) -> Bool {
        guard var journal = loadJournal(),
              let services = services(using: client) else { return false }

        var servicesByID: [UInt64: IOHIDServiceClient] = [:]
        for service in services {
            guard let id = registryID(of: service) else { continue }
            servicesByID[id] = service
        }
        let reservedRegistryIDs = Set(journal.entries.map(\.registryID))
        let connectedDevices = preservingConnectedEntries ? servicesByID.compactMapValues(identity(of:)) : [:]

        for entry in journal.entriesToRestore(preserving: connectedDevices) {
            guard let service = service(for: entry,
                                        in: services,
                                        servicesByID: servicesByID,
                                        reservedRegistryIDs: reservedRegistryIDs) else {
                // A mouse that left took its values with it, and a returning one
                // starts from the system's. Keeping its entry would hold the
                // recovery open, and with it the uninstall, until a restart.
                if hasLeft(registryID: entry.registryID) {
                    journal.remove(registryID: entry.registryID)
                }
                continue
            }
            if setAndVerify(entry.original, key: entry.key, on: service) {
                journal.remove(registryID: entry.registryID)
            }
        }
        // After the mice: with it off first, a chosen speed would act as an
        // acceleration level for a moment.
        if !preservingConnectedEntries, let original = journal.linearScalingOriginal,
           MouseLinearScaling.write(original) {
            journal.linearScalingOriginal = nil
        }
        return writeJournal(journal) && journal.isEmpty
    }

    /// Turns linear scaling on for a chosen speed, saving the system's value first.
    static func enableLinearScaling(in journal: inout MouseAccelerationRecoveryJournal) -> Bool {
        guard let current = MouseLinearScaling.read() else { return false }
        if journal.linearScalingOriginal == nil, current.rawValue != 1 {
            var updated = journal
            updated.linearScalingOriginal = current
            guard writeJournal(updated) else { return false }
            journal = updated
        }
        return MouseLinearScaling.write(.init(rawValue: 1, isBoolean: current.isBoolean))
    }

    static func restoreLinearScaling(in journal: inout MouseAccelerationRecoveryJournal) {
        guard let original = journal.linearScalingOriginal, MouseLinearScaling.write(original) else { return }
        var updated = journal
        updated.linearScalingOriginal = nil
        if writeJournal(updated) { journal = updated }
    }

    private static func hasLeft(registryID: UInt64) -> Bool {
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IORegistryEntryIDMatching(registryID))
        guard service != IO_OBJECT_NULL else { return true }
        IOObjectRelease(service)
        return false
    }

    static func journalForMutation() -> MouseAccelerationRecoveryJournal? {
        loadJournal()
    }

    static func record(_ entry: MouseAccelerationRecoveryEntry,
                       in journal: inout MouseAccelerationRecoveryJournal) -> Bool {
        var updated = journal
        updated.upsert(entry)
        guard writeJournal(updated) else { return false }
        journal = updated
        return true
    }

    static func remove(registryID: UInt64,
                       from journal: inout MouseAccelerationRecoveryJournal) -> Bool {
        var updated = journal
        updated.remove(registryID: registryID)
        guard writeJournal(updated) else { return false }
        journal = updated
        return true
    }

    static func hasPendingEntries() -> Bool {
        guard let url = journalURL,
              FileManager.default.fileExists(atPath: url.path) else { return false }
        guard let journal = loadJournal() else { return true }
        return !journal.isEmpty
    }

    static func services(using client: IOHIDEventSystemClient) -> [IOHIDServiceClient]? {
        IOHIDEventSystemClientCopyServices(client) as? [IOHIDServiceClient]
    }

    static func registryID(of service: IOHIDServiceClient) -> UInt64? {
        let value = (IOHIDServiceClientGetRegistryID(service) as? NSNumber)?.uint64Value
        return MouseAccelerationSupport.validatedRegistryID(value)
    }

    static func identity(of service: IOHIDServiceClient) -> MouseAccelerationDeviceIdentity? {
        guard registryID(of: service) != nil else { return nil }
        return MouseAccelerationDeviceIdentity(
            vendorID: numberProperty("VendorID", of: service),
            productID: numberProperty("ProductID", of: service),
            locationID: numberProperty("LocationID", of: service),
            transport: stringProperty("Transport", of: service),
            physicalUniqueID: stringProperty("PhysicalDeviceUniqueID", of: service),
            serialNumber: stringProperty("SerialNumber", of: service)
        )
    }

    static func isMouse(_ service: IOHIDServiceClient) -> Bool {
        guard IOHIDServiceClientConformsTo(service,
                                           UInt32(kHIDPage_GenericDesktop),
                                           UInt32(kHIDUsage_GD_Mouse)) != 0 else {
            return false
        }
        let accelerationType = stringProperty(MouseAccelerationSupport.pointerAccelerationTypeKey,
                                              of: service)
        return accelerationType != MouseAccelerationSupport.trackpadAccelerationType
    }

    static func captureEntry(for service: IOHIDServiceClient,
                             registryID: UInt64,
                             identity: MouseAccelerationDeviceIdentity,
                             forSpeed: Bool) -> MouseAccelerationRecoveryEntry? {
        // A chosen speed lives in the acceleration key, and by then linear
        // scaling is this app's own value, not one to give back.
        if !forSpeed,
           let value = storedValue(for: MouseAccelerationSupport.linearScalingKey, on: service) {
            return MouseAccelerationRecoveryEntry(registryID: registryID,
                                                  identity: identity,
                                                  key: MouseAccelerationSupport.linearScalingKey,
                                                  original: value)
        }
        let key = accelerationKey(for: service)
        guard var value = storedValue(for: key, on: service) else { return nil }
        if key == MouseAccelerationSupport.mouseAccelerationKey, value.rawValue < 0,
           let system = MouseLinearScaling.systemAcceleration() {
            value = MouseAccelerationSupport.original(live: value, system: system)
        }
        return MouseAccelerationRecoveryEntry(registryID: registryID,
                                              identity: identity,
                                              key: key,
                                              original: value)
    }

    static func liveValue(for entry: MouseAccelerationRecoveryEntry,
                          on service: IOHIDServiceClient) -> MouseAccelerationStoredValue? {
        storedValue(for: entry.key, on: service)
    }

    static func applyTarget(for entry: MouseAccelerationRecoveryEntry,
                            speed: Double,
                            to service: IOHIDServiceClient) -> Bool {
        setAndVerify(MouseAccelerationSupport.targetValue(
                         for: entry.key,
                         originalIsBoolean: entry.original.isBoolean,
                         speed: speed
                     ),
                     key: entry.key,
                     on: service)
    }

    static func restore(_ entry: MouseAccelerationRecoveryEntry,
                        on service: IOHIDServiceClient) -> Bool {
        setAndVerify(entry.original, key: entry.key, on: service)
    }

    private static var journalURL: URL? {
        PrivateFileStore.containerURL?.appendingPathComponent(journalName, isDirectory: false)
    }

    private static func loadJournal() -> MouseAccelerationRecoveryJournal? {
        guard let bootTime = currentBootTime(), let url = journalURL else { return nil }
        guard FileManager.default.fileExists(atPath: url.path) else {
            return MouseAccelerationRecoveryJournal(bootTime: bootTime, entries: [])
        }
        guard let data = try? Data(contentsOf: url),
              let journal = try? JSONDecoder().decode(MouseAccelerationRecoveryJournal.self,
                                                      from: data) else { return nil }
        guard journal.bootTime == bootTime else {
            try? FileManager.default.removeItem(at: url)
            return MouseAccelerationRecoveryJournal(bootTime: bootTime, entries: [])
        }
        let registryIDs = journal.entries.map(\.registryID)
        guard Set(registryIDs).count == registryIDs.count,
              journal.entries.allSatisfy({
                  MouseAccelerationSupport.validatedRegistryID($0.registryID) != nil
                      && MouseAccelerationSupport.isRestorableKey($0.key)
              }) else { return nil }
        return journal
    }

    @discardableResult
    private static func writeJournal(_ journal: MouseAccelerationRecoveryJournal) -> Bool {
        guard let url = journalURL else { return false }
        if journal.isEmpty {
            if FileManager.default.fileExists(atPath: url.path) {
                do {
                    try FileManager.default.removeItem(at: url)
                } catch {
                    return false
                }
            }
            return true
        }
        guard let container = PrivateFileStore.containerURL,
              PrivateFileStore.createDirectory(at: container),
              let data = try? JSONEncoder().encode(journal) else { return false }
        return PrivateFileStore.write(data, to: url)
    }

    private static func currentBootTime() -> Int64? {
        var bootTime = timeval()
        var size = MemoryLayout<timeval>.stride
        guard sysctlbyname("kern.boottime", &bootTime, &size, nil, 0) == 0,
              bootTime.tv_sec > 0 else { return nil }
        return Int64(bootTime.tv_sec)
    }

    private static func accelerationKey(for service: IOHIDServiceClient) -> String {
        if let key = stringProperty(MouseAccelerationSupport.pointerAccelerationTypeKey,
                                    of: service),
           key == MouseAccelerationSupport.pointerAccelerationKey
            || key == MouseAccelerationSupport.mouseAccelerationKey {
            return key
        }
        if storedValue(for: MouseAccelerationSupport.pointerAccelerationKey, on: service) != nil {
            return MouseAccelerationSupport.pointerAccelerationKey
        }
        return MouseAccelerationSupport.mouseAccelerationKey
    }

    private static func service(for entry: MouseAccelerationRecoveryEntry,
                                in services: [IOHIDServiceClient],
                                servicesByID: [UInt64: IOHIDServiceClient],
                                reservedRegistryIDs: Set<UInt64>) -> IOHIDServiceClient? {
        if let exact = servicesByID[entry.registryID],
           let liveIdentity = identity(of: exact),
           entry.identity.matches(liveIdentity) {
            return exact
        }
        guard entry.identity.canMatchAcrossRegistryIDs else { return nil }
        let matches = services.filter { service in
            guard isMouse(service),
                  let registryID = registryID(of: service),
                  !reservedRegistryIDs.contains(registryID),
                  let liveIdentity = identity(of: service) else { return false }
            return entry.identity.matches(liveIdentity)
        }
        return matches.count == 1 ? matches[0] : nil
    }

    private static func storedValue(for key: String,
                                    on service: IOHIDServiceClient) -> MouseAccelerationStoredValue? {
        guard let value = IOHIDServiceClientCopyProperty(service, key as CFString),
              let number = value as? NSNumber else { return nil }
        return MouseAccelerationStoredValue(
            rawValue: number.int64Value,
            isBoolean: CFGetTypeID(value) == CFBooleanGetTypeID()
        )
    }

    private static func setAndVerify(_ value: MouseAccelerationStoredValue,
                                     key: String,
                                     on service: IOHIDServiceClient) -> Bool {
        if storedValue(for: key, on: service) == value { return true }
        guard IOHIDServiceClientSetProperty(service, key as CFString, cfValue(value)) == true else {
            return false
        }
        return storedValue(for: key, on: service) == value
    }

    private static func cfValue(_ value: MouseAccelerationStoredValue) -> CFTypeRef {
        if value.isBoolean {
            return value.rawValue == 0 ? kCFBooleanFalse : kCFBooleanTrue
        }
        return value.rawValue as CFNumber
    }

    private static func numberProperty(_ key: String,
                                       of service: IOHIDServiceClient) -> Int64? {
        (IOHIDServiceClientCopyProperty(service, key as CFString) as? NSNumber)?.int64Value
    }

    private static func stringProperty(_ key: String,
                                       of service: IOHIDServiceClient) -> String? {
        guard let value = IOHIDServiceClientCopyProperty(service, key as CFString) else {
            return nil
        }
        if let string = value as? String, !string.isEmpty { return string }
        return nil
    }
}
