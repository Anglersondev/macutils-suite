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
        guard let current = Int(currentDPI.trimmingCharacters(in: .whitespacesAndNewlines)),
              let desired = Int(desiredDPI.trimmingCharacters(in: .whitespacesAndNewlines)),
              current > 0, desired > 0, speedRange.contains(baseSpeed)
        else { return nil }

        let ratio = Double(desired) / Double(current)
        // The zero end of the slider is still a moving cursor. Work from a
        // nonzero offset so raising the sensitivity there can still help.
        let offset = 0.0625
        let rawSpeed = (baseSpeed + offset) * ratio - offset
        let speed = min(max(rawSpeed, speedRange.lowerBound), speedRange.upperBound)
        return Estimate(ratio: ratio, speed: speed, hitLimit: !speedRange.contains(rawSpeed))
    }
}
