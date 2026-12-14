// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint
// Modifications Copyright (C) 2026 Anglerson

import SwiftUI

/// First-run experience, also reachable later through Settings › About.
/// The person chooses what they want first; only then does the app explain and
/// request the permissions that choice actually needs.
enum OnboardingMode {
    case full

    func title(_ strings: Strings) -> String {
        strings.obStepWelcomeTitle
    }
}

private enum OnboardingStep: Int, CaseIterable {
    case welcome, purpose, permissions, done

    var symbol: String {
        switch self {
        case .welcome: return "globe"
        case .purpose: return "square.grid.2x2"
        case .permissions: return "lock.shield"
        case .done: return "checkmark"
        }
    }

    func title(_ strings: Strings, hub: FeatureHubStrings) -> String {
        switch self {
        case .welcome: return strings.obLanguageLabel
        case .purpose: return hub.tabFeatures
        case .permissions: return hub.tabPermissions
        case .done: return strings.obStepDoneTitle
        }
    }
}

struct OnboardingView: View {
    var mode: OnboardingMode = .full
    var onFinish: () -> Void

    @ObservedObject private var l10n = L10n.shared
    /// Persisted so the flow resumes where it stopped — macOS relaunches the
    /// app when Screen Recording is granted mid-onboarding.
    @AppStorage(DefaultsKey.onboardingStep) private var index = 0
    @State private var selectedFeatures: Set<AppFeature>
    @State private var selectedPreset: FeaturePreset?
    @State private var bulkAddedFeatures: Set<AppFeature> = []

    init(mode: OnboardingMode = .full, onFinish: @escaping () -> Void) {
        self.mode = mode
        self.onFinish = onFinish
        let defaults = UserDefaults.standard
        let selectionWasApplied = defaults.bool(forKey: DefaultsKey.hasOnboarded)
            || defaults.integer(forKey: DefaultsKey.onboardingStep) >= 2
        // Startup has already installed the first-run preset and any features
        // declared in the settings file. Show the selection Continue will save.
        let features = Set(AppFeature.allCases.filter(\.isAvailable))
        _selectedFeatures = State(initialValue: features)
        _selectedPreset = State(initialValue: !selectionWasApplied && features == FeaturePreset.essential.features
            ? .essential : nil)
    }

    private var setupPermissions: [AppPermission] {
        let permissions = Set(selectedFeatures.flatMap(\.onboardingPermissions))
        return [.accessibility, .screenRecording].filter { permissions.contains($0) }
    }
    private let steps = OnboardingStep.allCases
    private var current: OnboardingStep { OnboardingStep(rawValue: index) ?? .welcome }
    private var hub: FeatureHubStrings { FeatureStrings.hub(l10n.language) }

    var body: some View {
        HStack(spacing: 0) {
            stepRail
            VStack(spacing: 0) {
                ScrollView {
                    content
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 30)
                        .padding(.top, 38)
                        .padding(.bottom, 24)
                }
                .id(current)

                Divider()
                navigationBar
            }
            .background(Color(nsColor: .windowBackgroundColor))
        }
        .frame(width: 800, height: 554)
        .tint(Brand.accent)
        .onAppear {
            if !steps.indices.contains(index) { index = 0 }
            PermissionGuideOverlay.suppressed = true
        }
        .onDisappear {
            PermissionGuideOverlay.suppressed = false
        }
    }

    private var stepRail: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 10) {
                BrandTiles(size: 43).accessibilityHidden(true)
                Text(AppInfo.name)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .accessibilityAddTraits(.isHeader)
            }

            VStack(alignment: .leading, spacing: 5) {
                ForEach(steps, id: \.self) { step in
                    let selected = current == step
                    let finished = step.rawValue < current.rawValue
                    HStack(spacing: 9) {
                        Image(systemName: finished ? "checkmark.circle.fill" : step.symbol)
                            .font(.system(size: 13, weight: .medium))
                            .frame(width: 22)
                            .foregroundStyle(finished || selected ? Brand.highlight : .white.opacity(0.6))
                            .accessibilityHidden(true)
                        Text(step.title(l10n.s, hub: hub))
                            .font(.system(size: 12, weight: selected ? .semibold : .medium))
                            .foregroundStyle(.white.opacity(selected ? 1 : 0.74))
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 9)
                    .background(.white.opacity(selected ? 0.13 : 0), in: RoundedRectangle(cornerRadius: 8))
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.top, 43)
        .padding(.horizontal, 17)
        .padding(.bottom, 20)
        .frame(width: 198, alignment: .leading)
        .frame(maxHeight: .infinity, alignment: .topLeading)
        .background {
            LinearGradient(colors: [Color(red: 0.09, green: 0.17, blue: 0.34),
                                    Color(red: 0.055, green: 0.10, blue: 0.23)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea(.container, edges: .top)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch current {
        case .welcome: WelcomeStep()
        case .purpose: PurposeStep(selectedFeatures: $selectedFeatures,
                                   selectedPreset: $selectedPreset,
                                   bulkAddedFeatures: $bulkAddedFeatures)
        case .permissions: SelectedPermissionsStep(features: selectedFeatures,
                                                   permissions: setupPermissions)
        case .done: DoneStep()
        }
    }

    private var navigationBar: some View {
        HStack {
            if current != .welcome {
                Button {
                    index = max(0, index - 1)
                } label: {
                    Label(l10n.s.obBack, systemImage: "chevron.left")
                }
                .buttonStyle(.bordered)
            }

            Spacer()

            Button {
                if current == .done {
                    index = 0
                    onFinish()
                } else {
                    if current == .purpose {
                        FeatureRuntime.shared.replaceAvailable(
                            with: selectedFeatures,
                            enabling: selectedPreset?.enableKeys ?? [],
                            preservingEnableSettingsFor: bulkAddedFeatures)
                    }
                    index += 1
                }
            } label: {
                HStack(spacing: 8) {
                    Text(primaryButtonTitle)
                    Image(systemName: current == .done ? "checkmark" : "arrow.right")
                        .accessibilityHidden(true)
                }
            }
            .keyboardShortcut(.defaultAction)
            .controlSize(.large)
            .buttonStyle(.borderedProminent)
        }
        .padding(.horizontal, 26)
        .padding(.vertical, 13)
        .background(Color(nsColor: .controlBackgroundColor))
    }

    private var primaryButtonTitle: String {
        if index >= steps.count - 1 { return l10n.s.obStart }
        return l10n.s.obContinue
    }
}

// MARK: - Step 1: welcome & language

private struct WelcomeStep: View {
    @ObservedObject private var l10n = L10n.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            StepHeader(icon: "globe",
                       title: l10n.s.obStepWelcomeTitle,
                       subtitle: l10n.s.obStepWelcomeBody)

            Picker(l10n.s.obLanguageLabel, selection: $l10n.language) {
                ForEach(AppLanguage.allCases) { language in
                    Text(language.displayName).tag(language)
                }
            }
            .pickerStyle(.menu)
            .controlSize(.large)
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 12) {
                featureRow(icon: "gauge.with.dots.needle.50percent",
                           title: l10n.s.obWelcomeBullet2Title, text: l10n.s.obWelcomeBullet2Body)
                Divider()
                featureRow(icon: "rectangle.on.rectangle",
                           title: l10n.s.obWelcomeBullet3Title, text: l10n.s.obWelcomeBullet3Body)
                Divider()
                featureRow(icon: "bolt.fill",
                           title: l10n.s.obWelcomeBullet1Title, text: l10n.s.obWelcomeBullet1Body)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func featureRow(icon: String, title: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Brand.accent)
                .frame(width: 32, height: 32)
                .background(Brand.accent.opacity(0.10), in: RoundedRectangle(cornerRadius: 8))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 13, weight: .semibold))
                Text(text).font(.callout).foregroundStyle(.secondary)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - Purpose step

/// Presets are quick starts, while the catalog below allows an exact choice.
/// Both use the Features hub's own names and descriptions so setup stays
/// consistent with what the person can change later.
private struct PurposeStep: View {
    @ObservedObject private var l10n = L10n.shared
    @Binding var selectedFeatures: Set<AppFeature>
    @Binding var selectedPreset: FeaturePreset?
    @Binding var bulkAddedFeatures: Set<AppFeature>
    @State private var browsingFeatures = false
    @State private var query = ""

    private var hub: FeatureHubStrings { FeatureStrings.hub(l10n.language) }

    var body: some View {
        let installable = Set(AppFeature.allCases.filter { $0.installBlockedReason == nil })
        VStack(alignment: .leading, spacing: 18) {
            StepHeader(icon: "square.grid.2x2",
                       title: l10n.s.obPurposeTitle,
                       subtitle: l10n.s.obPurposeBody)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 155), spacing: 9)], spacing: 9) {
                ForEach(FeaturePreset.allCases) { preset in
                    bundleCard(preset)
                }
            }

            DisclosureGroup(isExpanded: $browsingFeatures) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                        TextField(hub.searchPlaceholder, text: $query)
                            .textFieldStyle(.plain)
                        Button(hub.installAllButton) {
                            bulkAddedFeatures.formUnion(installable.subtracting(selectedFeatures))
                            selectedFeatures = installable
                            selectedPreset = nil
                        }
                        .disabled(selectedFeatures == installable)
                    }
                    .padding(8)
                    .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 7))

                    // An eager stack keeps the enclosing scroll view's geometry stable.
                    ForEach(FeatureGroup.allCases, id: \.self) { group in
                        let matches = AppFeature.features(in: group).filter { feature in
                            let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
                            return term.isEmpty || feature.hubTitle(l10n.s, hub: hub).localizedStandardContains(term)
                                || feature.hubDescription(hub).localizedStandardContains(term)
                        }
                        if !matches.isEmpty {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(groupTitle(group)).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                                ForEach(matches, id: \.self) { feature in featureCard(feature) }
                            }
                        }
                    }
                }
                .padding(.top, 12)
            } label: {
                HStack {
                    Text(hub.tabFeatures).font(.headline)
                    Spacer()
                    Text(String(format: hub.activeCountFormat, selectedFeatures.count, installable.count))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(12)
            .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 10))

            Text(l10n.s.obPurposeSkip)
                .font(.callout)
                .foregroundStyle(.secondary)
        }
    }

    private func name(_ preset: FeaturePreset) -> String {
        switch preset {
        case .essential: return hub.presetEssentialName
        case .windows: return hub.presetWindowsName
        case .battery: return hub.presetBatteryName
        }
    }

    private func caption(_ preset: FeaturePreset) -> String {
        switch preset {
        case .essential: return hub.presetEssentialDesc
        case .windows: return hub.presetWindowsDesc
        case .battery: return hub.presetBatteryDesc
        }
    }

    private func bundleCard(_ preset: FeaturePreset) -> some View {
        let selected = selectedPreset == preset
        return Button {
            selectedPreset = preset
            selectedFeatures = preset.features
            bulkAddedFeatures.removeAll()
        } label: {
            VStack(alignment: .leading, spacing: 9) {
                HStack {
                    Image(systemName: preset.symbolName)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Brand.accent)
                    Spacer(minLength: 4)
                    Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(selected ? Brand.accent : Color.secondary.opacity(0.55))
                }
                .accessibilityHidden(true)
                Text(name(preset))
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.primary)
                Text(caption(preset))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 117, maxHeight: .infinity, alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(selected ? Brand.accent.opacity(0.12) : Color.primary.opacity(0.05))
            )
            .overlay {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(selected ? Brand.accent.opacity(0.45) : .clear,
                                  lineWidth: 1)
            }
            .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(name(preset)). \(caption(preset))")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func featureCard(_ feature: AppFeature) -> some View {
        let selected = selectedFeatures.contains(feature)
        // The picker writes availability through the same runtime gate as the
        // hub, so a feature this Mac cannot run would silently stay off after
        // being ticked here. It is shown and refused instead, exactly as the
        // hub row does it.
        let blocked = feature.installBlockedReason
        let card = Button {
            selectedPreset = nil
            if selected {
                selectedFeatures.remove(feature)
                if feature == .notch {
                    selectedFeatures.subtract(AppFeature.dynamicIslandExtensions)
                }
                bulkAddedFeatures.formIntersection(selectedFeatures)
            } else {
                selectedFeatures.formUnion(feature.initialInstallGroup)
            }
        } label: {
            HStack(spacing: 10) {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(selected
                          ? AnyShapeStyle(Brand.gradient)
                          : AnyShapeStyle(Color.secondary.opacity(0.16)))
                    .frame(width: 32, height: 32)
                    .overlay {
                        Image(systemName: feature.symbolName)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(selected ? AnyShapeStyle(.white) : AnyShapeStyle(.secondary))
                            .accessibilityHidden(true)
                    }
                VStack(alignment: .leading, spacing: 2) {
                    Text(feature.hubTitle(l10n.s, hub: hub))
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(.primary)
                    Text(feature.hubDescription(hub))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(selected ? Brand.accent : Color.secondary.opacity(0.45))
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(selected ? Brand.accent.opacity(0.09) : Color.primary.opacity(0.035))
            )
            .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(blocked != nil)
        .opacity(blocked == nil ? 1 : 0.4)
        .saturation(blocked == nil ? 1 : 0)
        .accessibilityLabel("\(feature.hubTitle(l10n.s, hub: hub)). \(feature.hubDescription(hub))"
                            + (blocked.map { ". \($0)" } ?? ""))
        .accessibilityAddTraits(selected ? .isSelected : [])
        // .help() never fires on a disabled control, so the tooltip sits on a
        // wrapper outside it, the same way the Features hub row does it.
        return HStack(spacing: 0) { card }.help(blocked ?? "")
    }

    private func groupTitle(_ group: FeatureGroup) -> String {
        switch group {
        case .windowsDock: return hub.groupWindowsDock
        case .mouseKeyboard: return hub.groupMouseKeyboard
        case .clipboardFiles: return hub.groupClipboardFiles
        case .sound: return hub.groupSound
        case .energyDisplay: return hub.groupEnergyDisplay
        case .tools: return hub.groupTools
        case .dynamicIsland: return FeatureStrings.notch(l10n.language).title
        case .monitor: return hub.groupMonitor
        }
    }
}

private struct SelectedPermissionsStep: View {
    @ObservedObject private var l10n = L10n.shared
    @State private var showingOtherPermissions = false
    let features: Set<AppFeature>
    let permissions: [AppPermission]

    private var hub: FeatureHubStrings { FeatureStrings.hub(l10n.language) }
    private var otherPermissions: [AppPermission] {
        AppPermission.allCases.filter { !permissions.contains($0) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            StepHeader(icon: "key.horizontal.fill",
                       title: hub.tabPermissions,
                       subtitle: hub.permissionsIntro)

            VStack(alignment: .leading, spacing: 12) {
                Text(hub.onboardingSelectedPermissionsTitle)
                    .font(.headline)

                if permissions.isEmpty {
                    Label(hub.onboardingNoSelectedPermissions,
                          systemImage: "checkmark.circle.fill")
                        .foregroundStyle(.secondary)
                } else {
                    VStack(spacing: 0) {
                        ForEach(Array(permissions.enumerated()), id: \.offset) { index, permission in
                            if index > 0 { Divider().padding(.vertical, 12) }
                            VStack(alignment: .leading, spacing: 8) {
                                PermissionRow(kind: permission == .accessibility
                                              ? .accessibility : .screenRecording)
                                Text(permission.explainer(hub))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Text(String(format: hub.usedByFormat,
                                            featureNames(for: permission)))
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.primary.opacity(0.05))
            )

            DisclosureGroup(isExpanded: $showingOtherPermissions) {
                VStack(alignment: .leading, spacing: 14) {
                    PermissionsPortalSections(hub: hub,
                                              visiblePermissions: otherPermissions)
                }
                .padding(.top, 12)
            } label: {
                VStack(alignment: .leading, spacing: 3) {
                    Text(hub.onboardingOtherPermissionsTitle)
                        .font(.headline)
                    Text(hub.onboardingOtherPermissionsCaption)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.primary.opacity(0.05))
            )

            Text(l10n.s.permissionRestartNote)
                .font(.caption)
                .foregroundStyle(.tertiary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func featureNames(for permission: AppPermission) -> String {
        features
            .filter { $0.onboardingPermissions.contains(permission) }
            .map { $0.hubTitle(l10n.s, hub: hub) }
            // Localized: a plain sort orders by Unicode scalar, which throws
            // every accented name past Z. On the first screen someone sees,
            // in a language with accents, that reads as a list in no order.
            .sorted { $0.localizedStandardCompare($1) == .orderedAscending }
            .joined(separator: ", ")
    }
}

// MARK: - Done

private struct DoneStep: View {
    @ObservedObject private var l10n = L10n.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            StepHeader(icon: "checkmark",
                       title: l10n.s.obStepDoneTitle,
                       subtitle: l10n.s.obStepDoneBody)

            HStack(alignment: .center, spacing: 16) {
                Image(systemName: "menubar.arrow.up.rectangle")
                    .font(.system(size: 29, weight: .medium))
                    .foregroundStyle(Brand.accent)
                    .frame(width: 50, height: 50)
                    .accessibilityHidden(true)
                Text(l10n.s.obDoneHint)
                    .font(.body)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Brand.accent.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
        }
    }
}

private struct StepHeader: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Brand.accent)
                .frame(width: 38, height: 38)
                .background(Brand.accent.opacity(0.11), in: RoundedRectangle(cornerRadius: 10))
                .accessibilityHidden(true)
            Text(title)
                .font(.system(size: 28, weight: .semibold))
                .accessibilityAddTraits(.isHeader)
            Text(subtitle)
                .font(.body)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
