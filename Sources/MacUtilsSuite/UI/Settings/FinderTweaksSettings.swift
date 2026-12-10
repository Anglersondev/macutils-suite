// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import SwiftUI

/// Finder your way, as sections of the Finder page. Each switch writes
/// Finder's own preference at once; the ones Finder reads only at launch
/// gather behind one Restart Finder button.
struct FinderTweaksSettings: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var permissions = Permissions.shared
    @ObservedObject private var service = FinderTweaksService.shared
    @AppStorage(DefaultsKey.finderWindowSizeEnabled) private var sizeEnabled = false
    @AppStorage(DefaultsKey.finderWindowWidth) private var width = 1100.0
    @AppStorage(DefaultsKey.finderWindowHeight) private var height = 700.0
    @AppStorage(DefaultsKey.finderWindowPlacement) private var placement = "center"
    @State private var noWindowNote = false

    private var text: FinderTweaksStrings { .localized(l10n.language) }

    var body: some View {
        Group {
            windowsSection
            barsSection
            viewSection
            filesSection
            applySection
        }
        .onAppear { service.reload() }
    }

    private var windowsSection: some View {
        Section {
            Toggle(text.windowSize, isOn: $sizeEnabled)
                .onChange(of: sizeEnabled) { _, on in
                    if on { Permissions.shared.requestMissing(for: [.finderTweaks]) }
                    service.syncWindowSizer()
                }
            Text(text.windowSizeCaption)
                .font(.caption)
                .foregroundStyle(.secondary)
            if sizeEnabled {
                HStack(spacing: 12) {
                    dimensionField(text.width, value: $width)
                    Text("×").foregroundStyle(.secondary)
                    dimensionField(text.height, value: $height)
                    Spacer(minLength: 8)
                    Button(text.useCurrentWindow) {
                        if let size = service.frontWindowSize() {
                            width = size.width.rounded()
                            height = size.height.rounded()
                            noWindowNote = false
                        } else {
                            noWindowNote = true
                        }
                    }
                }
                if noWindowNote {
                    Text(text.noFinderWindow)
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
                Picker(text.placement, selection: $placement) {
                    Text(text.placementCenter).tag("center")
                    Text(text.placementFinder).tag("finder")
                }
                if !permissions.accessibility {
                    Label(text.accessibilityNeeded, systemImage: "exclamationmark.triangle.fill")
                        .font(.caption)
                        .foregroundStyle(.orange)
                    PermissionRow(kind: .accessibility)
                }
            }
            Picker(text.newWindowsShow, selection: choiceBinding(.newWindowTarget)) {
                Text(text.targetRecents).tag("PfAF")
                Text(text.targetHome).tag("PfHm")
                Text(text.targetDesktop).tag("PfDe")
                Text(text.targetDocuments).tag("PfDo")
                Text(text.targetDownloads).tag(FinderTweaksService.downloadsTarget)
            }
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(text.sideBySide)
                    Text(text.sideBySideCaption)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 8)
                Button {
                    service.openSideBySide()
                } label: {
                    Image(systemName: "rectangle.split.2x1")
                }
                .help(text.sideBySide)
                .accessibilityLabel(text.sideBySide)
            }
        } header: {
            Text(text.hubTitle)
        }
        .settingsFormSectionAnchor(.finderTweaks)
    }

    private var barsSection: some View {
        Section(text.sectionBars) {
            tweakToggle(.tabBar, text.tabBar)
            tweakToggle(.foldersInTabs, text.foldersInTabs)
            tweakToggle(.pathBar, text.pathBar)
            tweakToggle(.statusBar, text.statusBar)
            tweakToggle(.fullPathInTitle, text.fullPathInTitle)
        }
    }

    private var viewSection: some View {
        Section(text.sectionView) {
            Picker(text.viewStyle, selection: choiceBinding(.viewStyle)) {
                Label(text.viewIcons, systemImage: "square.grid.2x2").tag("icnv")
                Label(text.viewList, systemImage: "list.bullet").tag("Nlsv")
                Label(text.viewColumns, systemImage: "rectangle.split.3x1").tag("clmv")
                Label(text.viewGallery, systemImage: "rectangle.grid.1x2").tag("glyv")
            }
            Picker(text.groupBy, selection: choiceBinding(.groupBy)) {
                Text(text.groupNone).tag("None")
                Text(text.groupKind).tag("Kind")
                Text(text.groupName).tag("Name")
                Text(text.groupDateModified).tag("Date Modified")
                Text(text.groupDateAdded).tag("Date Added")
                Text(text.groupSize).tag("Size")
                Text(text.groupApplication).tag("Application")
            }
            Text(text.viewCaption)
                .font(.caption)
                .foregroundStyle(.secondary)
            tweakToggle(.foldersFirst, text.foldersFirst)
            tweakToggle(.foldersFirstOnDesktop, text.foldersFirstDesktop)
        }
    }

    private var filesSection: some View {
        Section(text.sectionFiles) {
            tweakToggle(.showExtensions, text.showExtensions)
            tweakToggle(.showHidden, text.showHidden)
            Toggle(text.showLibrary, isOn: Binding(get: { service.libraryVisible },
                                                   set: { service.setLibraryVisible($0) }))
            tweakToggle(.noExtensionWarning, text.noExtensionWarning)
            tweakToggle(.searchCurrentFolder, text.searchCurrentFolder)
            tweakToggle(.emptyTrashAfter30Days, text.emptyTrash)
            Toggle(text.noDSStore, isOn: Binding(
                get: { service.tweaks[.noDSStoreOnNetwork] == true && service.tweaks[.noDSStoreOnUSB] == true },
                set: { on in
                    service.set(.noDSStoreOnNetwork, on)
                    service.set(.noDSStoreOnUSB, on)
                }))
        }
    }

    private var applySection: some View {
        Section {
            HStack(spacing: 10) {
                if service.needsRestart {
                    Label(text.pending, systemImage: "arrow.clockwise.circle.fill")
                        .foregroundStyle(.orange)
                }
                Spacer(minLength: 8)
                Button(text.restartButton) { service.restartFinder() }
                    .buttonStyle(.borderedProminent)
                    .disabled(!service.needsRestart)
            }
            Text(text.restartCaption)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(text.restoreNote)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func tweakToggle(_ tweak: FinderTweak, _ title: String) -> some View {
        Toggle(title, isOn: Binding(get: { service.tweaks[tweak] ?? false },
                                    set: { service.set(tweak, $0) }))
    }

    private func choiceBinding(_ choice: FinderChoice) -> Binding<String> {
        Binding(get: { service.choices[choice] ?? choice.systemDefault },
                set: { service.set(choice, $0) })
    }

    private func dimensionField(_ title: String, value: Binding<Double>) -> some View {
        HStack(spacing: 6) {
            Text(title).foregroundStyle(.secondary)
            TextField(title, value: value, format: .number.precision(.fractionLength(0)))
                .labelsHidden()
                .multilineTextAlignment(.trailing)
                .frame(width: 64)
        }
    }
}
