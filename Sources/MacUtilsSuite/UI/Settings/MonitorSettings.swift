// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint
// Modifications Copyright (C) 2026 Anglerson

import AppKit
import Combine
import SwiftUI

/// The "Monitor" settings page: pick what shows next to the menu bar icon, how
/// it looks and how often it refreshes, which blocks appear in the panel, when
/// to warn, and which metrics draw a history graph. Everything is opt-in or
/// reversible, so users keep only what they find useful. The live menu bar
/// preview stays pinned while the choices that change it scroll under it.
struct MonitorSettings: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var features = FeatureRuntime.shared

    @AppStorage(DefaultsKey.menuBarCombineTemperatures) private var combineTemperatures = true
    @AppStorage(DefaultsKey.menuBarStackProcessors) private var stackProcessors = false
    @AppStorage(DefaultsKey.menuBarStackTop) private var stackTop = ""
    @AppStorage(DefaultsKey.menuBarStackBottom) private var stackBottom = ""
    @AppStorage(DefaultsKey.menuBarExtraStacks) private var extraStackStorage = ""
    @AppStorage(DefaultsKey.menuBarSeparateMetrics) private var separateMetrics = false
    @AppStorage(DefaultsKey.menuBarReadingClicks) private var readingClicks = false
    @AppStorage(DefaultsKey.menuBarMetricSpacing) private var metricSpacing = "standard"
    @AppStorage(DefaultsKey.menuBarMetricAppearance) private var metricAppearance = "values"
    @AppStorage(DefaultsKey.menuBarHideIconWithMetrics) private var hideIconWithMetrics = false
    @AppStorage(DefaultsKey.monitorInterval) private var interval = 2
    @AppStorage(DefaultsKey.monitorGraphScale) private var graphScale = true
    @AppStorage(DefaultsKey.temperatureUnit) private var temperatureUnit = TemperatureUnit.celsius.rawValue
    @AppStorage(DefaultsKey.cpuTemperatureMode) private var cpuTemperatureMode = CPUTemperatureMode.average.rawValue
    @AppStorage(DefaultsKey.networkSpeedUnit) private var networkSpeedUnit = NetworkSpeedUnit.bytes
    @AppStorage(DefaultsKey.monitorMemoryMetric) private var memoryMetric = "used"
    @AppStorage(DefaultsKey.panelShowFanControl) private var showFanControl = true
    /// List is the default; the tiles stay one click away.
    @AppStorage(DefaultsKey.monitorMenuBarLayout) private var menuBarLayout = FeatureHubLayout.list.rawValue
    @State private var confirmingHideIcon = false
    @State private var stackPickerMetrics: [MenuBarMetric] = []

    var body: some View {
        // A plain stack, not a lazy one: a lazy stack estimates the rows it
        // has not built yet, and with the taller Bars options this page kept
        // it re-measuring and re-anchoring without ever settling, which hung
        // Settings on the first scroll. Pinned headers exist only on lazy
        // stacks, so the preview sits above the scroll view instead, where it
        // also stays in view for the shared units further down that change it.
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 6) {
                Text(l10n.s.monitorMenuBarPreview)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                MenuBarMetricsPreview()
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, SettingsLayout.pageInset)
            .padding(.vertical, 10)
            Divider()
            ScrollView {
                VStack(alignment: .leading, spacing: SettingsLayout.groupSpacing) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(FeatureStrings.settingsPages(l10n.language).monitorDescription)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    groupHeading(l10n.s.monitorMenuBarSection, symbol: "menubar.rectangle")
                    menuBarCard
                    menuBarStyleCard
                    groupHeading(l10n.s.monitorPanelSection, symbol: "macwindow")
                    panelCard
                    if AppFeature.fanControl.isAvailable {
                        fanControlCard
                            .settingsSectionAnchor(.fanControl)
                    }
                    groupHeading(FeatureStrings.monitorLayout(l10n.language).shared, symbol: "slider.horizontal.3")
                    readingsCard
                    alertsCard.settingsSectionAnchor(.monitorAlerts)
                }
                .frame(maxWidth: .infinity)
                .padding(SettingsLayout.pageInset)
            }
        }
        .toggleStyle(.switch)
        .onAppear {
            interval = Defaults.sanitizedMonitorInterval(interval)
            metricAppearance = Defaults.sanitizedMenuBarMetricAppearance(metricAppearance)
            if TemperatureUnit(rawValue: temperatureUnit) == nil {
                temperatureUnit = TemperatureUnit.celsius.rawValue
            }
            memoryMetric = Defaults.sanitizedMonitorMemoryMetric(memoryMetric)
        }
    }

    /// Splits the page into what the menu bar shows, what the panel shows,
    /// and what both share, so an option is never read as the other's.
    private func groupHeading(_ title: String, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Divider()
            Label(title, systemImage: symbol)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.primary)
                .accessibilityAddTraits(.isHeader)
        }
        .padding(.top, 8)
    }

    private var extraStrings: MonitorExtraStrings { MonitorExtraStrings.localized(l10n.language) }

    private var appearanceStrings: MenuBarAppearanceStrings {
        FeatureStrings.menuBarAppearance(l10n.language)
    }

    private var appearance: MenuBarMetricAppearance {
        MenuBarMetricAppearance(rawValue: Defaults.sanitizedMenuBarMetricAppearance(metricAppearance)) ?? .values
    }

    /// The readings that can sit in the menu bar, as tiles in the order they
    /// appear there.
    private var menuBarCard: some View {
        let layoutText = FeatureHubLayoutStrings.localized(l10n.language)
        return SettingsCard {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(l10n.s.monitorMenuBarCaption)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Picker(layoutText.viewAs, selection: $menuBarLayout) {
                    Label(layoutText.list, systemImage: "list.bullet").tag(FeatureHubLayout.list.rawValue)
                    Label(layoutText.cards, systemImage: "square.grid.2x2").tag(FeatureHubLayout.cards.rawValue)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .fixedSize()
            }
            if menuBarLayout == FeatureHubLayout.cards.rawValue {
                MenuBarMetricTiles()
            } else {
                MenuBarModuleList()
            }
            Text(FeatureStrings.notchEditor(l10n.language).reorderHint)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    /// Turning the icon off asks first and says how to get back in, since
    /// the menu bar may then hold only readings.
    private var hideIconBinding: Binding<Bool> {
        Binding(get: { hideIconWithMetrics },
                set: { hide in
                    if hide { confirmingHideIcon = true } else { hideIconWithMetrics = false }
                })
    }

    private var menuBarStyleCard: some View {
        SettingsCard(title: appearanceStrings.label) {
            HStack(spacing: 10) {
                MenuBarStyleChoice(appearance: .values, title: appearanceStrings.values,
                                   selected: appearance == .values) { metricAppearance = "values" }
                MenuBarStyleChoice(appearance: .bars, title: appearanceStrings.bars,
                                   selected: appearance == .bars) { metricAppearance = "bars" }
            }
            Text(appearanceStrings.caption)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            if appearance == .bars {
                MenuBarUsageBarSettings(strings: appearanceStrings)
            } else {
                SettingsRow(symbol: "thermometer.medium", title: l10n.s.monitorCombineTemperatures,
                            caption: l10n.s.monitorCombineTemperaturesCaption) {
                    Toggle(l10n.s.monitorCombineTemperatures, isOn: $combineTemperatures).labelsHidden()
                }
            }
            SettingsRow(symbol: "rectangle.split.1x2", title: appearanceStrings.stackProcessors) {
                Toggle(appearanceStrings.stackProcessors, isOn: $stackProcessors).labelsHidden()
            }
            if stackProcessors {
                stackGroupSettings
            }
            Divider()
            SettingsRow(symbol: "arrow.left.and.right", title: l10n.s.menuBarSpacingLabel) {
                Picker(l10n.s.menuBarSpacingLabel, selection: $metricSpacing) {
                    Text(l10n.s.menuBarSpacingStandard).tag("standard")
                    Text(l10n.s.menuBarSpacingCompact).tag("compact")
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .fixedSize()
            }
            SettingsRow(symbol: "eye.slash", title: l10n.s.menuBarHideIconToggle,
                        caption: l10n.s.menuBarHideIconCaption) {
                Toggle(l10n.s.menuBarHideIconToggle, isOn: hideIconBinding).labelsHidden()
            }
            .alert(MenuBarModuleStrings.localized(l10n.language).hideIconTitle,
                   isPresented: $confirmingHideIcon) {
                Button(MenuBarModuleStrings.localized(l10n.language).hideIconConfirm) {
                    hideIconWithMetrics = true
                }
                Button(MenuBarModuleStrings.localized(l10n.language).cancel, role: .cancel) {}
            } message: {
                Text(MenuBarModuleStrings.localized(l10n.language).hideIconMessage)
            }
            SettingsRow(symbol: "rectangle.split.3x1", title: l10n.s.monitorSeparateMenuBarMetrics,
                        caption: appearance.allowsCombinedTemperatures
                            ? l10n.s.monitorSeparateMenuBarMetricsCaption : nil) {
                Toggle(l10n.s.monitorSeparateMenuBarMetrics, isOn: $separateMetrics).labelsHidden()
            }
            // Separate items already open their own details.
            if !separateMetrics {
                SettingsRow(symbol: "cursorarrow.click", title: l10n.s.monitorMenuBarReadingClicks,
                            caption: l10n.s.monitorMenuBarReadingClicksCaption) {
                    Toggle(l10n.s.monitorMenuBarReadingClicks, isOn: $readingClicks).labelsHidden()
                }
            }
        }
    }

    private var primaryStack: MenuBarMetricPair {
        MenuBarMetricPair(
            top: MenuBarRenderer.stackMetric(top: true, saved: stackTop, metrics: stackPickerMetrics),
            bottom: MenuBarRenderer.stackMetric(top: false, saved: stackBottom, metrics: stackPickerMetrics))
    }

    private var extraStacks: [MenuBarMetricPair] { MenuBarMetricPair.decode(extraStackStorage) }

    private var stackGroupSettings: some View {
        let extras = extraStacks
        let occupied = Set(primaryStack.metrics + extras.flatMap(\.metrics))
        let unused = stackPickerMetrics.filter { !occupied.contains($0) }
        return VStack(alignment: .leading, spacing: 10) {
            stackGroup(primaryStack, excluding: Set(extras.flatMap(\.metrics))) { updated in
                stackTop = updated.top.rawValue
                stackBottom = updated.bottom.rawValue
            }
            ForEach(extras.indices, id: \.self) { index in
                let other = extras.enumerated().filter { $0.offset != index }.flatMap { $0.element.metrics }
                Divider()
                stackGroup(extras[index], excluding: Set(primaryStack.metrics + other)) { updated in
                    var groups = extraStacks
                    guard groups.indices.contains(index) else { return }
                    groups[index] = updated
                    extraStackStorage = MenuBarMetricPair.encode(groups)
                }
                Button(role: .destructive) {
                    var groups = extraStacks
                    guard groups.indices.contains(index) else { return }
                    groups.remove(at: index)
                    extraStackStorage = MenuBarMetricPair.encode(groups)
                } label: {
                    Label(appearanceStrings.removeStack, systemImage: "minus.circle")
                }
                .buttonStyle(.borderless)
            }
            Button {
                guard unused.count >= 2 else { return }
                extraStackStorage = MenuBarMetricPair.encode(extras + [
                    MenuBarMetricPair(top: unused[0], bottom: unused[1])
                ])
            } label: {
                Label(appearanceStrings.addStack, systemImage: "plus.circle")
            }
            .disabled(unused.count < 2)
            .buttonStyle(.borderless)
        }
        .onAppear(perform: refreshStackPickerMetrics)
        .onReceive(NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification)) { _ in
            refreshStackPickerMetrics()
        }
    }

    private func refreshStackPickerMetrics() {
        let updated = MenuBarMetric.enabled(in: .standard)
        if updated != stackPickerMetrics { stackPickerMetrics = updated }
    }

    private func stackGroup(_ group: MenuBarMetricPair, excluding occupied: Set<MenuBarMetric>,
                            update: @escaping (MenuBarMetricPair) -> Void) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            stackMetricPicker(top: true, selected: group.top, excluding: occupied) { metric in
                update(MenuBarMetricPair(top: metric, bottom: metric == group.bottom ? group.top : group.bottom))
            }
            stackMetricPicker(top: false, selected: group.bottom, excluding: occupied) { metric in
                update(MenuBarMetricPair(top: metric == group.top ? group.bottom : group.top, bottom: metric))
            }
        }
    }

    private func stackMetricPicker(top: Bool, selected: MenuBarMetric, excluding occupied: Set<MenuBarMetric>,
                                   update: @escaping (MenuBarMetric) -> Void) -> some View {
        let selection = Binding(get: { selected }, set: update)
        return Picker(top ? appearanceStrings.stackTop : appearanceStrings.stackBottom, selection: selection) {
            ForEach(stackPickerMetrics.filter { !occupied.contains($0) || $0 == selected }) { metric in
                Text(metric.title(l10n.s)).tag(metric)
            }
            if !stackPickerMetrics.contains(selected) {
                Text(selected.title(l10n.s)).tag(selected).disabled(true)
            }
        }
        .pickerStyle(.menu)
    }

    private var readingsCard: some View {
        SettingsCard {
            SettingsRow(symbol: "timer", title: l10n.s.monitorIntervalLabel) {
                HStack(spacing: 6) {
                    intervalChip(1, title: l10n.s.monitorInterval1)
                    intervalChip(2, title: l10n.s.monitorInterval2)
                    intervalChip(5, title: l10n.s.monitorInterval5)
                }
            }
            SettingsRow(symbol: "thermometer.medium", title: l10n.s.temperatures) {
                Picker(l10n.s.temperatures, selection: $temperatureUnit) {
                    Text("°C").tag(TemperatureUnit.celsius.rawValue)
                    Text("°F").tag(TemperatureUnit.fahrenheit.rawValue)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .fixedSize()
            }
            SettingsRow(symbol: "cpu", title: extraStrings.cpuTemperature) {
                Picker(extraStrings.cpuTemperature, selection: $cpuTemperatureMode) {
                    ForEach(CPUTemperatureMode.allCases, id: \.rawValue) { mode in
                        Text(mode.title(l10n.language)).tag(mode.rawValue)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .fixedSize()
            }
            if AppFeature.monitorNetwork.isAvailable {
                let title = FeatureStrings.monitorLayout(l10n.language).networkSpeedUnit
                SettingsRow(symbol: "network", title: title) {
                    Picker(title, selection: $networkSpeedUnit) {
                        Text("MB/s").tag(NetworkSpeedUnit.bytes)
                        Text("Mbps").tag(NetworkSpeedUnit.bits)
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    .fixedSize()
                }
            }
            if AppFeature.monitorMemory.isAvailable {
                SettingsRow(symbol: "memorychip", title: l10n.s.monitorMemoryMetricLabel) {
                    Picker(l10n.s.monitorMemoryMetricLabel, selection: $memoryMetric) {
                        Text(l10n.s.memoryMetricUsed).tag("used")
                        Text(l10n.s.memoryMetricApp).tag("app")
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    .fixedSize()
                }
            }
        }
    }

    private func intervalChip(_ seconds: Int, title: String) -> some View {
        let selected = interval == seconds
        return Button {
            interval = seconds
        } label: {
            Text(title)
                .font(.system(size: 11, weight: .medium))
                .lineLimit(1)
                .foregroundStyle(selected ? Brand.accent : .primary)
                .padding(.horizontal, 10)
                .frame(height: 26)
                .background(selected ? Brand.accent.opacity(0.12) : Color.secondary.opacity(0.06),
                            in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .strokeBorder(selected ? Brand.accent.opacity(0.7) : .clear, lineWidth: 1)
                }
                .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private var alertsCard: some View {
        SettingsCard(title: FeatureStrings.monitorAlerts(l10n.language).section) {
            MonitorAlertsControls(compact: false)
        }
    }

    private var panelCard: some View {
        SettingsCard {
            MonitorPanelConfig(tiles: true)
            Text(l10n.s.monitorPanelConfigHint)
                .font(.caption)
                .foregroundStyle(.secondary)
            SettingsRow(symbol: "arrow.up.to.line", title: GraphScaleStrings.localized(l10n.language).title) {
                Toggle(GraphScaleStrings.localized(l10n.language).title, isOn: $graphScale).labelsHidden()
            }
        }
    }

    private var fanControlCard: some View {
        let fanStrings = FeatureStrings.fanControl(l10n.language)
        return SettingsCard {
            SettingsRow(symbol: "fanblades.fill", title: fanStrings.title, badge: l10n.s.betaBadge,
                        caption: fanStrings.settingsCaption) {
                Toggle(fanStrings.showInPanel, isOn: $showFanControl).labelsHidden()
            }
            Text(l10n.s.betaFeatureWarning)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.leading, settingsRowTextInset)
        }
    }
}

/// Values or bars, each drawn the way the menu bar would draw a CPU reading.
private struct MenuBarStyleChoice: View {
    let appearance: MenuBarMetricAppearance
    let title: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                mockup
                    .frame(maxWidth: .infinity)
                    .frame(height: 36)
                    .background(Color.black.opacity(0.82), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                Text(title)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(selected ? Brand.accent : .primary)
            }
            .padding(8)
            .frame(maxWidth: .infinity)
            .background(selected ? Brand.accent.opacity(0.10) : Color.secondary.opacity(0.05),
                        in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(selected ? Brand.accent.opacity(0.55) : .clear, lineWidth: 1)
            }
            .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    // The same proportions the real blocks use (MenuBarRenderer), reduced to
    // a CPU sample so the two styles read as themselves.
    @ViewBuilder
    private var mockup: some View {
        switch appearance {
        case .values:
            HStack(spacing: 10) {
                block(label: "CPU", value: "42%")
                block(label: "RAM", value: "61%")
            }
        case .bars:
            HStack(spacing: 10) {
                bar(label: "CPU", fraction: 0.42)
                bar(label: "RAM", fraction: 0.61)
            }
        }
    }

    private func block(label: String, value: String) -> some View {
        VStack(spacing: -1) {
            Text(label)
                .font(.system(size: 6.6, weight: .medium))
            Text(value)
                .font(.system(size: 12, weight: .semibold, design: .monospaced))
        }
        .foregroundStyle(.white)
    }

    private func bar(label: String, fraction: CGFloat) -> some View {
        HStack(spacing: 2) {
            VStack(spacing: -1.8) {
                ForEach(Array(label.enumerated()), id: \.offset) { _, character in
                    Text(String(character))
                        .font(.system(size: 6.1, weight: .semibold))
                }
            }
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 2.2, style: .continuous)
                    .stroke(Color.white, lineWidth: 1.15)
                RoundedRectangle(cornerRadius: 1.2, style: .continuous)
                    .fill(Color(red: 0.39, green: 0.82, blue: 1.0))
                    .frame(width: 4.8, height: 13.8 * fraction)
                    .padding(.bottom, 2.1)
            }
            .frame(width: 9, height: 18)
        }
        .foregroundStyle(.white)
    }
}

/// The menu bar readings as tiles: drag to put them in order, click the
/// checkmark to show or hide one. The order stays independent from which
/// metrics are visible, so toggles do not reshuffle it.
private struct MenuBarMetricTiles: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var features = FeatureRuntime.shared
    @AppStorage(DefaultsKey.menuBarMetricOrder) private var metricOrder = ""
    @State private var order: [MenuBarMetric] = MenuBarMetric.order(in: .standard)
    @State private var dragging: MenuBarMetric?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            LazyVGrid(columns: monitorTokenColumns, spacing: 8) {
                ForEach(visibleOrder) { metric in
                    // Dragging moves within the full saved order, so metrics
                    // hidden by the hub keep their slot for their return.
                    PanelReorderableItem(item: metric, order: $order, dragging: $dragging) {
                        MenuBarMetricTile(metric: metric)
                    }
                }
            }
            .monitorTokenGroup()
        }
        .onAppear { order = MenuBarMetric.order(in: .standard) }
        .onChange(of: order) { _, order in
            // Only a drag writes; reloading the saved order must not.
            if order != MenuBarMetric.order(in: .standard) { MenuBarMetric.setOrder(order) }
        }
        .onChange(of: metricOrder) { _, _ in order = MenuBarMetric.order(in: .standard) }
    }

    /// Metrics whose family left the hub keep their saved slot but stay out
    /// of the editor until they return.
    private var visibleOrder: [MenuBarMetric] {
        order.filter { $0.feature.isAvailable && $0.isAvailableOnCurrentHardware }
    }
}

extension MenuBarMetric: PanelOrderItem {}

/// One reading, backed by its own key so the preview above updates the
/// moment it is ticked. A reading with its own option carries it in its card.
private struct MenuBarMetricTile: View {
    @ObservedObject private var l10n = L10n.shared
    @Environment(\.colorScheme) private var colorScheme
    let metric: MenuBarMetric
    @AppStorage private var shown: Bool
    private var choices = MenuBarMetricChoices()

    init(metric: MenuBarMetric) {
        self.metric = metric
        _shown = AppStorage(wrappedValue: false, metric.defaultsKey)
    }

    var body: some View {
        MonitorToken(symbol: metric.symbolName, title: metric.title(l10n.s), included: $shown,
                     options: choices.options(for: metric, strings: l10n.s, colorScheme: colorScheme),
                     optionsSummary: choices.summary(for: metric, strings: l10n.s, language: l10n.language))
    }
}

/// The per-reading options the menu bar offers, shared by the tiles and the
/// list so both edit the same keys the same way.
struct MenuBarMetricChoices: DynamicProperty {
    @AppStorage(DefaultsKey.menuBarMemoryStyle) private var memoryStyle = "percent"
    @AppStorage(DefaultsKey.menuBarNetworkUploadFirst) private var uploadFirst = false
    @AppStorage(DiskMenuBarStyle.defaultsKey) private var diskStyle = DiskMenuBarStyle.percent

    func hasOptions(_ metric: MenuBarMetric) -> Bool {
        metric == .memory || metric == .network || metric == .diskUsage
    }

    /// The list shows the summary as a subtitle only when it names a choice;
    /// memory without its dot has nothing to name.
    func namesChoice(_ metric: MenuBarMetric) -> Bool {
        guard hasOptions(metric) else { return false }
        return metric != .memory || Defaults.sanitizedMenuBarMemoryStyle(memoryStyle) != "percent"
    }

    /// What the reading's option makes the menu bar show, in its own terms.
    func summary(for metric: MenuBarMetric, strings: Strings, language: AppLanguage) -> String {
        let l10n = (s: strings, language: language)
        switch metric {
        case .memory:
            return Defaults.sanitizedMenuBarMemoryStyle(memoryStyle) != "percent"
                ? l10n.s.monitorMemoryPressureDot : FeatureStrings.mouseClickDebounce(l10n.language).moreOptions
        case .network: return uploadFirst ? "↑ ↓" : "↓ ↑"
        case .diskUsage:
            switch diskStyle {
            case DiskMenuBarStyle.free: return l10n.s.diskMenuBarAvailableSpace
            case DiskMenuBarStyle.used: return l10n.s.diskMenuBarUsedSpace
            default: return l10n.s.diskMenuBarUsedPercentage
            }
        default: return ""
        }
    }

    func options(for metric: MenuBarMetric, strings: Strings, colorScheme: ColorScheme) -> AnyView? {
        let l10n = (s: strings, colorScheme: colorScheme)
        switch metric {
        case .memory:
            return AnyView(MonitorTokenOption(
                symbol: "circle.fill",
                title: l10n.s.monitorMemoryPressureDot,
                tint: PanelMetricColor.green(for: colorScheme),
                isOn: Binding(get: { Defaults.sanitizedMenuBarMemoryStyle(memoryStyle) != "percent" },
                              set: { memoryStyle = $0 ? "both" : "percent" })))
        case .network:
            return AnyView(MonitorTokenOption(symbol: "arrow.up.arrow.down",
                                                 title: l10n.s.monitorNetworkUploadFirst,
                                                 isOn: $uploadFirst))
        case .diskUsage:
            return AnyView(Picker(l10n.s.diskMenuBarStyleLabel, selection: $diskStyle) {
                Text(l10n.s.diskMenuBarUsedPercentage).tag(DiskMenuBarStyle.percent)
                Text(l10n.s.diskMenuBarAvailableSpace).tag(DiskMenuBarStyle.free)
                Text(l10n.s.diskMenuBarUsedSpace).tag(DiskMenuBarStyle.used)
            }
            .pickerStyle(.menu))
        default:
            return nil
        }
    }
}

/// The menu bar readings as a list, the way the menu bar shows them: what is
/// on the bar in its order, a minus to take one off, drag to reorder, and a
/// menu to add one. Same saved order and keys as the tiles, so switching
/// views changes nothing.
private struct MenuBarModuleList: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var features = FeatureRuntime.shared
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage(DefaultsKey.menuBarMetricOrder) private var metricOrder = ""
    @State private var order: [MenuBarMetric] = MenuBarMetric.order(in: .standard)
    @State private var shown: Set<MenuBarMetric> = MenuBarModuleList.readShown()
    @State private var dragging: MenuBarMetric?
    @State private var optionsFor: MenuBarMetric?
    private var choices = MenuBarMetricChoices()

    private var text: MenuBarModuleStrings { .localized(l10n.language) }

    /// Metrics whose family left the hub keep their saved slot but stay out
    /// of the editor until they return.
    private var candidates: [MenuBarMetric] {
        order.filter { $0.feature.isAvailable && $0.isAvailableOnCurrentHardware }
    }
    private var onBar: [MenuBarMetric] { candidates.filter { shown.contains($0) } }
    private var offBar: [MenuBarMetric] { candidates.filter { !shown.contains($0) } }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if onBar.isEmpty {
                Text(text.emptyBar)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 10)
                    .padding(.horizontal, 12)
            }
            ForEach(Array(onBar.enumerated()), id: \.element) { index, metric in
                if index > 0 { Divider().padding(.leading, 52) }
                PanelReorderableItem(item: metric, order: $order, dragging: $dragging) {
                    row(metric, index: index)
                }
            }
            Divider()
            addMenu
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
        }
        .background(Color.secondary.opacity(0.06), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .onAppear {
            order = MenuBarMetric.order(in: .standard)
            shown = Self.readShown()
        }
        .onChange(of: order) { _, order in
            // Only a drag writes; reloading the saved order must not.
            if order != MenuBarMetric.order(in: .standard) { MenuBarMetric.setOrder(order) }
        }
        .onChange(of: metricOrder) { _, _ in order = MenuBarMetric.order(in: .standard) }
        // The tiles, the panel and the preview write the same keys. Reading
        // fifteen booleans is cheap; the state only changes when the set does.
        .onReceive(NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification)
            .receive(on: RunLoop.main)) { _ in
            let current = Self.readShown()
            if current != shown { shown = current }
        }
    }

    private static func readShown() -> Set<MenuBarMetric> {
        Set(MenuBarMetric.allCases.filter { UserDefaults.standard.bool(forKey: $0.defaultsKey) })
    }

    private func row(_ metric: MenuBarMetric, index: Int) -> some View {
        let summary = choices.summary(for: metric, strings: l10n.s, language: l10n.language)
        return HStack(spacing: 10) {
            Image(systemName: "line.3.horizontal")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.tertiary)
                .frame(width: 14)
                .accessibilityHidden(true)
            Image(systemName: metric.symbolName)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 26, height: 26)
                .background(Color(red: 0.07, green: 0.54, blue: 0.37),
                            in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text(metric.title(l10n.s))
                    .lineLimit(1)
                if !summary.isEmpty && choices.namesChoice(metric) {
                    Text(summary)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 8)
            if choices.hasOptions(metric) {
                Button(text.options) { optionsFor = metric }
                    .buttonStyle(.borderless)
                    .controlSize(.small)
                    .popover(isPresented: Binding(get: { optionsFor == metric },
                                                  set: { if !$0 { optionsFor = nil } }),
                             arrowEdge: .bottom) {
                        VStack(alignment: .leading, spacing: 10) {
                            Label(metric.title(l10n.s), systemImage: metric.symbolName).font(.headline)
                            choices.options(for: metric, strings: l10n.s, colorScheme: colorScheme)
                        }
                        .padding(14)
                        .frame(width: 250, alignment: .leading)
                        .toggleStyle(.switch)
                    }
            }
            Button {
                setShown(metric, false)
            } label: {
                Image(systemName: "minus.circle.fill")
                    .font(.system(size: 15))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(Color.white, Color.red)
            }
            .buttonStyle(.plain)
            .help(text.remove)
            .accessibilityLabel("\(text.remove) \(metric.title(l10n.s))")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .contentShape(Rectangle())
        .contextMenu {
            Button(text.moveUp) { move(metric, by: -1) }
                .disabled(index == 0)
            Button(text.moveDown) { move(metric, by: 1) }
                .disabled(index == onBar.count - 1)
            Divider()
            Button(text.remove) { setShown(metric, false) }
        }
    }

    private var addMenu: some View {
        Menu {
            ForEach(offBar) { metric in
                Button {
                    add(metric)
                } label: {
                    Label(metric.title(l10n.s), systemImage: metric.symbolName)
                }
            }
        } label: {
            Label(offBar.isEmpty ? text.allAdded : text.addModule, systemImage: "plus.circle.fill")
        }
        .menuStyle(.borderlessButton)
        .fixedSize()
        .disabled(offBar.isEmpty)
    }

    private func setShown(_ metric: MenuBarMetric, _ on: Bool) {
        UserDefaults.standard.set(on, forKey: metric.defaultsKey)
        if on { shown.insert(metric) } else { shown.remove(metric) }
    }

    /// A new module goes to the end of the bar: right after the last one
    /// already showing, so it appears where the person is looking.
    private func add(_ metric: MenuBarMetric) {
        var next = order
        if let last = onBar.last, let from = next.firstIndex(of: metric),
           let anchor = next.firstIndex(of: last) {
            next.remove(at: from)
            let target = from < anchor ? anchor : anchor + 1
            next.insert(metric, at: min(target, next.count))
            order = next
        }
        setShown(metric, true)
    }

    /// Moves past the neighbouring module on the bar, skipping hidden ones.
    private func move(_ metric: MenuBarMetric, by step: Int) {
        let bar = onBar
        guard let position = bar.firstIndex(of: metric) else { return }
        let target = position + step
        guard bar.indices.contains(target),
              let from = order.firstIndex(of: metric),
              let to = order.firstIndex(of: bar[target]) else { return }
        var next = order
        next.swapAt(from, to)
        order = next
    }
}

private struct MenuBarUsageBarSettings: View {
    let strings: MenuBarAppearanceStrings

    @AppStorage(DefaultsKey.menuBarUsageBarNormalColor) private var normalColor = MenuBarUsageBarSupport.defaultNormalColor
    @AppStorage(DefaultsKey.menuBarUsageBarElevatedColor) private var elevatedColor = MenuBarUsageBarSupport.defaultElevatedColor
    @AppStorage(DefaultsKey.menuBarUsageBarCriticalColor) private var criticalColor = MenuBarUsageBarSupport.defaultCriticalColor
    @AppStorage(DefaultsKey.menuBarUsageBarMediumThreshold) private var mediumThreshold = MenuBarUsageBarSupport.defaultMediumThreshold
    @AppStorage(DefaultsKey.menuBarUsageBarHighThreshold) private var highThreshold = MenuBarUsageBarSupport.defaultHighThreshold

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(strings.customize)
                .font(.subheadline.weight(.semibold))

            ColorPicker(strings.normalColor,
                        selection: colorBinding($normalColor,
                                                fallback: MenuBarUsageBarSupport.defaultNormalColor),
                        supportsOpacity: false)
            ColorPicker(strings.mediumColor,
                        selection: colorBinding($elevatedColor,
                                                fallback: MenuBarUsageBarSupport.defaultElevatedColor),
                        supportsOpacity: false)
            ColorPicker(strings.highColor,
                        selection: colorBinding($criticalColor,
                                                fallback: MenuBarUsageBarSupport.defaultCriticalColor),
                        supportsOpacity: false)

            Divider()

            Stepper(value: mediumBinding, in: 1...99) {
                HStack {
                    Text(strings.mediumFrom)
                    Spacer()
                    Text("\(mediumThreshold)%")
                        .monospacedDigit()
                }
            }
            Stepper(value: highBinding, in: 2...100) {
                HStack {
                    Text(strings.highFrom)
                    Spacer()
                    Text("\(highThreshold)%")
                        .monospacedDigit()
                }
            }
        }
        .onAppear(perform: sanitize)
    }

    private var mediumBinding: Binding<Int> {
        Binding(get: { mediumThreshold },
                set: { mediumThreshold = min(max(1, $0), max(1, highThreshold - 1)) })
    }

    private var highBinding: Binding<Int> {
        Binding(get: { highThreshold },
                set: { highThreshold = min(100, max(mediumThreshold + 1, $0)) })
    }

    private func colorBinding(_ storage: Binding<String>, fallback: String) -> Binding<Color> {
        Binding {
            let rgb = MenuBarUsageBarSupport.rgb(for: storage.wrappedValue, fallback: fallback)
            return Color(red: rgb.red, green: rgb.green, blue: rgb.blue)
        } set: { color in
            guard let converted = NSColor(color).usingColorSpace(.sRGB) else { return }
            storage.wrappedValue = MenuBarUsageBarSupport.hex(red: Double(converted.redComponent),
                                                              green: Double(converted.greenComponent),
                                                              blue: Double(converted.blueComponent))
        }
    }

    private func sanitize() {
        normalColor = MenuBarUsageBarSupport.sanitizedColorHex(normalColor,
                                                               fallback: MenuBarUsageBarSupport.defaultNormalColor)
        elevatedColor = MenuBarUsageBarSupport.sanitizedColorHex(elevatedColor,
                                                                 fallback: MenuBarUsageBarSupport.defaultElevatedColor)
        criticalColor = MenuBarUsageBarSupport.sanitizedColorHex(criticalColor,
                                                                 fallback: MenuBarUsageBarSupport.defaultCriticalColor)
        let thresholds = MenuBarUsageBarSupport.thresholds(medium: mediumThreshold,
                                                           high: highThreshold)
        mediumThreshold = thresholds.medium
        highThreshold = thresholds.high
    }
}
