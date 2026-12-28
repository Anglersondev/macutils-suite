// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import SwiftUI

/// Pointer speed while mouse acceleration is off, for Settings and the panel.
/// It takes effect while it moves, so the hand can judge it.
struct MouseLinearSpeedSlider: View {
    @ObservedObject private var l10n = L10n.shared
    @AppStorage(DefaultsKey.mouseLinearSpeed) private var speed = MouseAccelerationSupport.defaultSpeed

    var body: some View {
        Slider(value: Binding(get: { MouseAccelerationSupport.sliderPosition(for: speed) },
                              set: { speed = MouseAccelerationSupport.speed(atSliderPosition: $0) }),
               in: -1...1) {
            Text(l10n.s.mouseTrackingSpeed)
        } minimumValueLabel: {
            Image(systemName: "tortoise")
        } maximumValueLabel: {
            Image(systemName: "hare")
        }
        .labelsHidden()
        .accessibilityLabel(l10n.s.mouseTrackingSpeed)
        .accessibilityValue(Self.readout(speed, language: l10n.language))
        .onChange(of: speed) { _, _ in MouseAccelerationService.shared.speedChanged() }
    }

    static func number(_ speed: Double, language: AppLanguage) -> String {
        MouseAccelerationSupport.sanitizedSpeed(speed)
            .formatted(.number.precision(.fractionLength(0...2)).grouping(.never)
                .locale(Locale(identifier: language.rawValue)))
    }

    static func readout(_ speed: Double, language: AppLanguage) -> String {
        number(speed, language: language) + "×"
    }
}

/// The slider with a typed value, small steps and ready-made speeds.
struct MouseLinearSpeedControls: View {
    @ObservedObject private var l10n = L10n.shared
    @AppStorage(DefaultsKey.mouseLinearSpeed) private var speed = MouseAccelerationSupport.defaultSpeed
    @State private var typed = ""
    @FocusState private var typing: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            MouseLinearSpeedSlider()
            HStack(spacing: 6) {
                TextField(l10n.s.mouseTrackingSpeed, text: $typed)
                    .labelsHidden()
                    .textFieldStyle(.roundedBorder)
                    .multilineTextAlignment(.trailing)
                    .monospacedDigit()
                    .frame(width: 58)
                    .focused($typing)
                    .onSubmit(commit)
                Text("×").foregroundStyle(.secondary)
                Stepper(l10n.s.mouseTrackingSpeed,
                        value: Binding(get: { speed },
                                       set: { speed = MouseAccelerationSupport.sanitizedSpeed($0) }),
                        in: MouseAccelerationSupport.speedRange, step: MouseAccelerationSupport.speedStep)
                    .labelsHidden()
                Spacer(minLength: 12)
                ForEach(MouseAccelerationSupport.speedPresets, id: \.self) { preset in
                    presetButton(preset)
                }
            }
            Text(MouseLinearSpeedStrings.caption(l10n.language))
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .onAppear(perform: showSpeed)
        .onChange(of: speed) { _, _ in showSpeed() }
        .onChange(of: l10n.language) { _, _ in showSpeed() }
        .onChange(of: typing) { _, focused in if !focused { commit() } }
    }

    @ViewBuilder private func presetButton(_ preset: Double) -> some View {
        let button = Button(MouseLinearSpeedSlider.readout(preset, language: l10n.language)) { speed = preset }
            .controlSize(.small)
            .monospacedDigit()
        if speed == preset {
            button.buttonStyle(.borderedProminent).accessibilityAddTraits(.isSelected)
        } else {
            button.buttonStyle(.bordered)
        }
    }

    private func showSpeed() {
        typed = MouseLinearSpeedSlider.number(speed, language: l10n.language)
    }

    private func commit() {
        if let value = MouseAccelerationSupport.speed(fromText: typed) { speed = value }
        showSpeed()
    }
}
