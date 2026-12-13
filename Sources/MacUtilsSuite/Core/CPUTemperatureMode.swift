// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// What the CPU temperature reading shows. The average is the default: it is
/// how hot the chip really is and does not jump with every short burst. The
/// hottest core stays available, and alerts always judge the peak.
enum CPUTemperatureMode: String, CaseIterable {
    case average, hottest

    static var current: CPUTemperatureMode {
        UserDefaults.standard.string(forKey: DefaultsKey.cpuTemperatureMode).flatMap(CPUTemperatureMode.init) ?? .average
    }

    func title(_ language: AppLanguage) -> String {
        let text = MonitorExtraStrings.localized(language)
        switch self {
        case .average: return text.average
        case .hottest: return text.hottest
        }
    }

    func detailTitle(_ language: AppLanguage) -> String {
        "\(MonitorExtraStrings.localized(language).cpuTemperature) · \(title(language))"
    }

    func value(average: Double?, peak: Double?) -> Double? {
        switch self {
        case .average: return average
        case .hottest: return peak
        }
    }
}
