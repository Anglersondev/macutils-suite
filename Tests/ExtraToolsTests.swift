// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import CoreGraphics
import Foundation

/// The optional tools added together: window grid, modes, presentation mode,
/// translate from screen, floating window, shortcut cheat sheet, screen ruler
/// and breaks. Their rules are pure, so they are pinned down here.
enum ExtraToolsTests {
    static func run(_ suite: TestSuite) {
        catalog(suite)
        strings(suite)
        windowGrid(suite)
        ruler(suite)
        breaks(suite)
        modes(suite)
        translate(suite)
        floatingWindow(suite)
        cheatsheet(suite)
    }

    static let features: [AppFeature] = [.windowOverview, .focusModes, .presentationMode, .screenTranslate,
                                          .floatingWindow, .shortcutCheatsheet, .screenRuler, .breaks]

    private static func catalog(_ suite: TestSuite) {
        for feature in features {
            suite.expect(!feature.installedByDefault, "\(feature.rawValue) is an optional install, off at first")
            suite.expect(feature.settingsDestination.sectionAnchor?.rawValue == feature.rawValue,
                         "\(feature.rawValue) opens its own Settings section")
            suite.expect(FeatureVisibilitySupport.features(for: feature.settingsDestination.page).contains(feature),
                         "\(feature.rawValue) keeps its Settings page alive")
        }
        suite.expect(AppFeature.windowOverview.group == .windowsDock, "the window grid lives with windows and Dock")
        suite.expect(features.dropFirst().allSatisfy { $0.group == .tools }, "the other tools live in Tools")
        suite.expect(AppFeature.windowOverview.permissions == [.accessibility, .screenRecording],
                     "the window grid asks for what it reads: windows and their pictures")
        suite.expect(AppFeature.focusModes.permissions.isEmpty && AppFeature.breaks.permissions.isEmpty,
                     "modes and breaks need no permission")
        suite.expect(AppFeature.breaks.enabledKeys == [DefaultsKey.breaksEnabled],
                     "installing breaks turns the reminders on")
        let roles: [GlobalShortcutRole] = [.windowOverview, .presentationMode, .screenTranslate, .floatingWindow,
                                           .shortcutCheatsheet, .screenRuler]
        let defaults = roles.map { $0.defaultShortcut.storageValue }
        suite.expect(Set(defaults).count == roles.count,
                     "each new tool has its own default shortcut")
    }

    private static func strings(_ suite: TestSuite) {
        for language in AppLanguage.allCases {
            let values: [String] = [
                WindowOverviewStrings.localized(language).title,
                FocusModesStrings.localized(language).title,
                PresentationModeStrings.localized(language).title,
                ScreenTranslateStrings.localized(language).title,
                FloatingWindowStrings.localized(language).title,
                ShortcutCheatsheetStrings.localized(language).title,
                ScreenRulerStrings.localized(language).title,
                BreaksStrings.localized(language).title,
            ]
            suite.expect(values.allSatisfy { !$0.isEmpty }, "every new tool has a name in \(language.rawValue)")
            suite.expect(FocusModesStrings.localized(language).activeFormat.contains("%@"),
                         "the active mode line names the mode in \(language.rawValue)")
            suite.expect(BreaksStrings.localized(language).panelCaption.contains("%@")
                            && BreaksStrings.localized(language).minutes.contains("%d")
                            && BreaksStrings.localized(language).seconds.contains("%d"),
                         "break times fill in their numbers in \(language.rawValue)")
        }
    }

    private static func windowGrid(_ suite: TestSuite) {
        suite.expect(WindowOverviewLayout.columns(tileWidth: 200, availableWidth: 1000) == 4,
                     "four 200-point tiles fit in 1000 points with their spacing")
        suite.expect(WindowOverviewLayout.columns(tileWidth: 500, availableWidth: 300) == 1,
                     "there is always one column")
        let roomy = WindowOverviewLayout.tileWidth(groupSizes: [2], in: CGSize(width: 1600, height: 900),
                                                   showsHeaders: true)
        suite.expect(roomy == WindowOverviewLayout.maximumTileWidth, "two windows get the largest tiles")
        let crowded = WindowOverviewLayout.tileWidth(groupSizes: [30, 30, 30], in: CGSize(width: 1200, height: 700),
                                                     showsHeaders: true)
        suite.expect(crowded == WindowOverviewLayout.minimumTileWidth,
                     "too many windows stop at the smallest readable tile and scroll")
        let fitted = WindowOverviewLayout.tileWidth(groupSizes: [6, 3], in: CGSize(width: 1400, height: 800),
                                                    showsHeaders: true)
        suite.expect(WindowOverviewLayout.height(groupSizes: [6, 3], tileWidth: fitted, availableWidth: 1400,
                                                 showsHeaders: true) <= 800,
                     "the chosen tile shows every window without scrolling")
        suite.expect(WindowOverviewLayout.move(from: 0, count: 7, columns: 3, dx: 0, dy: 1) == 3,
                     "down moves one row")
        suite.expect(WindowOverviewLayout.move(from: 5, count: 7, columns: 3, dx: 0, dy: 1) == 5,
                     "down on the last row stays put")
        suite.expect(WindowOverviewLayout.move(from: 6, count: 7, columns: 3, dx: 1, dy: 0) == 6,
                     "right on the last tile stays put")
        suite.expect(WindowOverviewLayout.move(from: 2, count: 0, columns: 3, dx: 1, dy: 0) == 0,
                     "an empty grid has nothing to select")
        // Rows on screen: [0 1] [2] [3 4 5] [6 7].
        func grouped(_ index: Int, _ dy: Int) -> Int {
            WindowOverviewLayout.move(from: index, groupSizes: [2, 1, 5], columns: 3, dx: 0, dy: dy)
        }
        suite.expect(grouped(0, 1) == 2 && grouped(1, 1) == 2, "down enters the next app, not the third tile on")
        suite.expect(grouped(2, 1) == 3 && grouped(3, -1) == 2, "down and up cross apps one row at a time")
        suite.expect(grouped(5, 1) == 7, "a shorter row takes its last tile")
        suite.expect(grouped(7, 1) == 7 && grouped(1, -1) == 1, "the grid's edges stay put")
        suite.expect(WindowOverviewLayout.move(from: 1, groupSizes: [2, 1], columns: 3, dx: 1, dy: 0) == 2,
                     "right walks into the next app")
        suite.expect(ShortcutCheatsheetSupport.holdWasUndisturbed(for: 1, sinceLastInput: 5)
                        && !ShortcutCheatsheetSupport.holdWasUndisturbed(for: 1, sinceLastInput: 0.4),
                     "Command held with Tab is the switcher, not the cheat sheet")
    }

    private static func ruler(_ suite: TestSuite) {
        let points = ScreenRulerSupport.measurement(from: CGPoint(x: 10, y: 10), to: CGPoint(x: 40, y: 50), scale: 1)
        suite.expect(points == .init(width: 30, height: 40, distance: 50), "a 3-4-5 drag measures 30 × 40, 50 across")
        let pixels = ScreenRulerSupport.measurement(from: CGPoint(x: 40, y: 50), to: CGPoint(x: 10, y: 10), scale: 2)
        suite.expect(pixels == .init(width: 60, height: 80, distance: 100),
                     "pixels double on a Retina display, whichever way the drag goes")
        suite.expect(ScreenRulerSupport.label(points) == "30 × 40", "the badge shows width × height")
        suite.expect(ScreenRulerSupport.clipboardText(points) == "30 × 40 (50)", "⌘C copies the size and diagonal")
        suite.expect(ScreenRulerSupport.clipboardText(.init(width: 120, height: 0, distance: 120)) == "120",
                     "a straight line copies one number")
        suite.expect(ScreenRulerUnit.sanitized("pixels") == .pixels && ScreenRulerUnit.sanitized("x") == .points,
                     "an unknown unit reads as points")
    }

    private static func breaks(_ suite: TestSuite) {
        suite.expect(BreaksSupport.sanitizedInterval(7) == BreaksSupport.defaultInterval
                        && BreaksSupport.sanitizedInterval(30) == 30,
                     "only offered intervals are kept")
        suite.expect(BreaksSupport.sanitizedLength(1) == BreaksSupport.defaultLength,
                     "only offered lengths are kept")
        suite.expect(BreaksSupport.awayThreshold(length: 20) == 120 && BreaksSupport.awayThreshold(length: 300) == 300,
                     "stepping away counts once it lasts the break, and never under two minutes")
        suite.expect(BreaksSupport.advance(active: 600, elapsed: 30, idle: 5, length: 300) == 630,
                     "use adds up")
        suite.expect(BreaksSupport.advance(active: 600, elapsed: 30, idle: 400, length: 300) == 0,
                     "time away starts the count over")
        suite.expect(!BreaksSupport.isDue(active: 49 * 60, intervalMinutes: 50)
                        && BreaksSupport.isDue(active: 50 * 60, intervalMinutes: 50),
                     "the reminder comes at the interval")
        suite.expect(BreaksSupport.minutesLeft(active: 50 * 60, intervalMinutes: 50) == 1,
                     "the panel never says zero minutes")
        suite.expect(BreaksSupport.minutesLeft(active: 0, intervalMinutes: 50) == 50, "a fresh count shows the interval")
        suite.expect(BreaksSupport.countdown(65) == "1:05" && BreaksSupport.countdown(-3) == "0:00",
                     "the countdown reads m:ss")
        suite.expect(BreaksStyle.sanitized("fullScreen") == .fullScreen && BreaksStyle.sanitized(nil) == .card,
                     "the quiet card is the default style")
        suite.expect(BreaksSupport.shouldTrackUse(remindersEnabled: true, remindersPaused: false,
                                                pomodoroInProgress: false, noticeVisible: false),
                     "regular reminders track active use while the reminder card is closed")
        suite.expect(!BreaksSupport.shouldTrackUse(remindersEnabled: false, remindersPaused: false,
                                                 pomodoroInProgress: false, noticeVisible: false),
                     "disabled reminders have no active-use polling")
        suite.expect(!BreaksSupport.shouldTrackUse(remindersEnabled: true, remindersPaused: true,
                                                 pomodoroInProgress: false, noticeVisible: false),
                     "pausing reminders stops active-use polling until they resume")
        suite.expect(!BreaksSupport.shouldTrackUse(remindersEnabled: true, remindersPaused: false,
                                                 pomodoroInProgress: true, noticeVisible: false),
                     "a Pomodoro cycle suppresses regular reminder polling even with its card hidden")
        suite.expect(!BreaksSupport.shouldTrackUse(remindersEnabled: true, remindersPaused: false,
                                                 pomodoroInProgress: false, noticeVisible: true),
                     "active-use polling waits until the break card is dismissed")
    }

    private static func modes(_ suite: TestSuite) {
        let presets = FocusModesStore.presets(work: "Work", meeting: "Meeting", game: "Game")
        suite.expect(presets.map(\.name) == ["Work", "Meeting", "Game"], "three starting modes, in order")
        suite.expect(!presets[0].hideOthers && presets[1].hideOthers && presets[2].hideOthers,
                     "meeting and game hide the other apps; work changes nothing until edited")
        suite.expect(presets.allSatisfy { FocusModesStore.symbols.contains($0.symbol) },
                     "the starting modes use offered icons")

        let suiteName = "dev.anglerson.macutilssuite.tests.ExtraTools.modes.\(UUID().uuidString)"
        guard let defaults = UserDefaults(suiteName: suiteName) else {
            suite.expect(false, "a scratch defaults domain opens")
            return
        }
        defer { defaults.removePersistentDomain(forName: suiteName) }
        suite.expect(FocusModesStore.load(from: defaults) == nil, "nothing saved reads as nil, so presets show")
        var edited = presets
        edited[0].openApps = ["com.apple.Notes"]
        edited[0].layoutID = UUID()
        FocusModesStore.store(edited, in: defaults)
        suite.expect(FocusModesStore.load(from: defaults) == edited, "modes come back as saved")
        defaults.set(Data("not json".utf8), forKey: DefaultsKey.focusModesProfiles)
        suite.expect(FocusModesStore.load(from: defaults) == [],
                     "an unreadable list reads as empty, never as the presets over the person's modes")
        defaults.set(Data(#"[{"name":"Old"}]"#.utf8), forKey: DefaultsKey.focusModesProfiles)
        let old = FocusModesStore.load(from: defaults)
        suite.expect(old?.count == 1 && old?.first?.name == "Old" && old?.first?.openApps == [],
                     "a mode saved with fewer fields still loads")
        let many = (0..<20).map { FocusModeProfile(name: "\($0)", symbol: "moon.fill") }
        FocusModesStore.store(many, in: defaults)
        suite.expect(FocusModesStore.load(from: defaults)?.count == FocusModesStore.maximumCount,
                     "the list is capped")

        suite.expect(FocusModesStore.cleanedApps([" a ", "", "b", "a"]) == ["a", "b"],
                     "app lists drop blanks and repeats and keep their order")
        let hidden = FocusModesStore.appsToHide(running: ["front", "mail", "notes", "own", "chat"],
                                                opening: ["notes"], front: "front", own: "own")
        suite.expect(hidden == ["mail", "chat"], "a mode hides every other app but its own, the front one and this app")
    }

    private static func translate(_ suite: TestSuite) {
        for language in AppLanguage.allCases {
            suite.expect(ScreenTranslateSupport.targetIdentifiers.contains(
                ScreenTranslateSupport.target(forAppLanguage: language.rawValue)),
                         "\(language.rawValue) maps to a language macOS translates")
        }
        suite.expect(ScreenTranslateSupport.target(forAppLanguage: "sk") == "en", "Slovak falls back to English")
        suite.expect(ScreenTranslateSupport.target(forAppLanguage: "nl") == "nl", "Dutch translates to Dutch")
        suite.expect(ScreenTranslateSupport.target(forAppLanguage: "zh-HK") == "zh-Hant",
                     "Hong Kong Chinese translates to Traditional Chinese")
        suite.expect(ScreenTranslateSupport.resolvedTarget(saved: "ja", appLanguage: "pt-BR") == "ja",
                     "a chosen language wins")
        suite.expect(ScreenTranslateSupport.resolvedTarget(saved: "xx", appLanguage: "pt-BR") == "pt-BR",
                     "an unknown saved language follows the app")
        suite.expect(ScreenTranslateSupport.resolvedTarget(saved: nil, appLanguage: "en-US") == "en",
                     "nothing saved follows the app")
    }

    private static func floatingWindow(_ suite: TestSuite) {
        suite.expect(FloatingWindowSupport.sanitizedFrameRate(15) == FloatingWindowSupport.defaultFrameRate
                        && FloatingWindowSupport.sanitizedFrameRate(30) == 30,
                     "only offered frame rates are kept")
        let window = CGRect(x: 100, y: 100, width: 800, height: 600)
        suite.expect(FloatingWindowSupport.crop(selection: CGRect(x: 150, y: 120, width: 200, height: 100),
                                                windowFrame: window)
                        == CGRect(x: 50, y: 20, width: 200, height: 100),
                     "the crop is in the window's own points from its corner")
        suite.expect(FloatingWindowSupport.crop(selection: CGRect(x: 0, y: 0, width: 120, height: 120),
                                                windowFrame: window) == nil,
                     "a selection that barely touches the window shows nothing")
    }

    private static func cheatsheet(_ suite: TestSuite) {
        typealias Support = ShortcutCheatsheetSupport
        suite.expect(Support.sanitizedDelay(5) == Support.defaultDelay && Support.sanitizedDelay(0.6) == 0.6,
                     "only offered hold times are kept")
        let entries: [Support.Entry] = [
            .init(menu: "File", title: "New", keys: "⌘N"),
            .init(menu: "File", title: "Export…", keys: nil),
            .init(menu: "Edit", title: "Copy", keys: "⌘C"),
            .init(menu: "File", title: "New", keys: "⌘N"),
            .init(menu: "View", title: "Zoom", keys: ""),
            .init(menu: "Edit", title: "Paste", keys: "⌘V"),
        ]
        let sections = Support.sections(from: entries)
        suite.expect(sections.map(\.title) == ["File", "Edit"], "menus keep menu bar order; ones without shortcuts go")
        suite.expect(sections.first?.rows == [.init(title: "New", keys: "⌘N")],
                     "a command listed twice shows once, and commands without keys are left out")

        let big = (0..<8).map { index in
            Support.Section(title: "Menu \(index)",
                            rows: (0..<(index % 3 + 3)).map { .init(title: "Item \($0)", keys: "⌘\($0)") })
        }
        suite.expect(Support.columnCount(sectionCount: 8, availableWidth: 2000) == Support.maximumColumns,
                     "a wide screen shows at most four columns")
        suite.expect(Support.columnCount(sectionCount: 2, availableWidth: 2000) == 2, "never more columns than menus")
        suite.expect(Support.columnCount(sectionCount: 5, availableWidth: 200) == 1, "a narrow screen keeps one column")
        suite.expect(Support.columnCount(sectionCount: 0, availableWidth: 2000) == 0, "no menus, no columns")
        let columns = Support.columns(big, count: 3)
        suite.expect(columns.count <= 3 && !columns.contains(where: \.isEmpty), "columns are filled, at most as asked")
        suite.expect(columns.flatMap { $0 } == big, "columns keep every menu, in order")
        suite.expect(Support.columns([], count: 3).isEmpty, "nothing to show, no columns")
        let size = Support.panelSize(columns: columns, maximumHeight: 300)
        suite.expect(size.height <= 300, "the sheet never outgrows the screen; the list scrolls")
        suite.expect(Support.panelSize(columns: [], maximumHeight: 900).width > 0, "an empty sheet still has room for its note")
    }
}
