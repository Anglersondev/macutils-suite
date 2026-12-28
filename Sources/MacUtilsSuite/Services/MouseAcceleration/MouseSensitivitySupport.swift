// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// Estimates a setting on the macOS tracking speed slider. The DPI ratio is
/// exact, but the macOS acceleration curve does not scale linearly in DPI.
enum MouseSensitivitySupport {
    static let speedRange = 0.0...3.0

    struct Estimate: Equatable {
        let ratio: Double
        let speed: Double
        let hitLimit: Bool
    }

    static func estimate(currentDPI: String, desiredDPI: String,
                         baseSpeed: Double) -> Estimate? {
        guard let ratio = ratio(currentDPI: currentDPI, desiredDPI: desiredDPI),
              speedRange.contains(baseSpeed) else { return nil }
        // The zero end of the slider is still a moving cursor. Work from a
        // nonzero offset so raising the sensitivity there can still help.
        let offset = 0.0625
        let rawSpeed = (baseSpeed + offset) * ratio - offset
        let speed = min(max(rawSpeed, speedRange.lowerBound), speedRange.upperBound)
        return Estimate(ratio: ratio, speed: speed, hitLimit: !speedRange.contains(rawSpeed))
    }

    /// Without acceleration the speed is a plain multiplier, so the DPI ratio
    /// carries over exactly instead of being estimated.
    static func linear(currentDPI: String, desiredDPI: String, baseSpeed: Double) -> Estimate? {
        guard let ratio = ratio(currentDPI: currentDPI, desiredDPI: desiredDPI),
              MouseAccelerationSupport.speedRange.contains(baseSpeed) else { return nil }
        let rawSpeed = baseSpeed * ratio
        return Estimate(ratio: ratio, speed: MouseAccelerationSupport.sanitizedSpeed(rawSpeed),
                        hitLimit: !MouseAccelerationSupport.speedRange.contains(rawSpeed))
    }

    private static func ratio(currentDPI: String, desiredDPI: String) -> Double? {
        guard let current = Int(currentDPI.trimmingCharacters(in: .whitespacesAndNewlines)),
              let desired = Int(desiredDPI.trimmingCharacters(in: .whitespacesAndNewlines)),
              current > 0, desired > 0 else { return nil }
        return Double(desired) / Double(current)
    }
}
