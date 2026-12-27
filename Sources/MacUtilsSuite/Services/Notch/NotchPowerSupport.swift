// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// What a change of the Mac's power is worth telling. Kept apart from the
/// service so each case can be checked without a battery.
enum NotchPowerEvent: Equatable {
    /// The adapter went in: with the charge started, already full, or held.
    case charging, charged, pluggedIn
    case unplugged
    /// The charge fell to a level that warns, or the adapter left it there.
    case low

    /// The parts of a power reading the notice depends on.
    struct Reading: Equatable {
        var percent: Int?
        var isCharging = false
        var externalConnected = false
    }

    /// Where the charge warns when the person chose no levels of their own:
    /// once with time to find the charger, and once when it is nearly out.
    static let defaultLevels = [20, 10]

    /// The levels of the low battery colors, when those are on, so the notice
    /// comes as the charge changes color. Otherwise the usual two.
    static func levels(in defaults: UserDefaults = .standard) -> [Int] {
        guard defaults.bool(forKey: DefaultsKey.notchLowBatteryTint) else { return defaultLevels }
        let red = NotchSupport.sanitizedLowBatteryThreshold(
            defaults.object(forKey: DefaultsKey.notchLowBatteryThreshold) as? Int ?? NotchSupport.defaultLowBatteryThreshold)
        guard defaults.bool(forKey: DefaultsKey.notchLowBatteryEarly) else { return [red] }
        let early = defaults.object(forKey: DefaultsKey.notchLowBatteryEarlyThreshold) as? Int
            ?? NotchSupport.defaultEarlyBatteryThreshold
        return [NotchSupport.earlyBatteryThreshold(early, above: red), red]
    }

    static func between(_ before: Reading, _ after: Reading, levels: [Int] = defaultLevels) -> Self? {
        if after.externalConnected {
            if after.percent == 100, !after.isCharging, before.isCharging || !before.externalConnected { return .charged }
            guard !before.externalConnected else { return nil }
            return after.isCharging ? .charging : .pluggedIn
        }
        // The charge can keep falling on a weak adapter, which is no warning
        // to look for one.
        if let percent = after.percent {
            let crossed = levels.contains { percent <= $0 && (before.percent ?? 0) > $0 }
            let left = before.externalConnected && levels.contains { percent <= $0 }
            if crossed || left { return .low }
        }
        return before.externalConnected ? .unplugged : nil
    }
}
