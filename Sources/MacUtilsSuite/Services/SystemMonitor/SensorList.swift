// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson
//
// Sensor names follow the SMC key catalog of Stats, Copyright (c) 2019
// Serhiy Mytrovtsiy, MIT License. See THIRD_PARTY_NOTICES.md.

import Foundation

/// Every temperature sensor the Mac's SMC answers, for the "All sensors" list.
/// Nothing here runs in the background: the list opens its own SMC connection
/// when it is expanded, reads on the panel's refresh, and closes when collapsed.
final class SensorList: ObservableObject {
    struct Reading: Identifiable, Equatable {
        let key: String
        let name: String
        let celsius: Double
        var id: String { key }
    }

    @Published private(set) var readings: [Reading] = []

    private let queue = DispatchQueue(label: "sensor-list", qos: .utility)
    private var client: SMCClient?
    private var keys: [SMCClient.Key] = []
    private var active = false

    func start() {
        active = true
        refresh()
    }

    func stop() {
        active = false
        readings = []
        queue.async { [weak self] in
            self?.client = nil
            self?.keys = []
        }
    }

    func refresh() {
        guard active else { return }
        let language = L10n.shared.language
        queue.async { [weak self] in
            guard let self else { return }
            if self.client == nil {
                self.client = SMCClient()
                // Temperature keys start with "T" and carry a numeric type.
                self.keys = self.client?.keys { $0.hasPrefix("T") }
                    .filter { ["flt ", "sp78", "ioft"].contains($0.dataType) } ?? []
            }
            guard let client = self.client else { return }
            let rows = self.keys.compactMap { key -> Reading? in
                guard let value = client.readValue(key), value >= 10, value < 125 else { return nil }
                return Reading(key: key.name, name: Self.name(for: key.name, language: language), celsius: value)
            }
            .sorted { ($0.name, $0.key) < ($1.name, $1.key) }
            DispatchQueue.main.async { [weak self] in
                guard let self, self.active, self.readings != rows else { return }
                self.readings = rows
            }
        }
    }

    /// A readable name from the key's family. Unknown families keep the raw key,
    /// which is still more honest than a guessed label.
    static func name(for key: String, language: AppLanguage) -> String {
        let text = MonitorExtraStrings.localized(language)
        switch key {
        case "TCMb": return text.cpuDieAverage
        case "TCMz": return text.cpuDieMaximum
        case "TPDX": return text.gpuDieMaximum
        case "TaLP": return text.airflowLeft
        case "TaRF": return text.airflowRight
        case "TH0x": return "SSD (NAND)"
        case "TB0T": return text.battery
        case "TB1T": return "\(text.battery) 1"
        case "TB2T": return "\(text.battery) 2"
        case "TW0P": return "Wi-Fi"
        default: break
        }
        let label: String
        switch key.prefix(2) {
        case "Tp": label = text.cpuPerformance
        case "Te": label = text.cpuEfficiency
        case "Tf": label = text.cpuCore
        case "Tg", "TG": label = "GPU"
        case "TC": label = "CPU"
        case "Tm": label = text.memory
        case "TB": label = text.battery
        case "TH": label = "SSD"
        case "Ta": label = text.airflow
        case "TW": label = text.wireless
        case "Ts": label = text.chassis
        case "TV": label = text.powerSupply
        case "TD": label = text.display
        default: return key
        }
        return "\(label) (\(key))"
    }

    static func title(_ language: AppLanguage) -> String {
        MonitorExtraStrings.localized(language).allSensors
    }
}
