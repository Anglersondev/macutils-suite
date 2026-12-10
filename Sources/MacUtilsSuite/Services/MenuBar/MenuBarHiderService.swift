// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import Combine

/// Hide menu bar icons. Two items of our own: an arrow, and a divider to its
/// left. Collapsing stretches the divider so every icon left of it slides
/// off the menu bar; expanding gives it back its width. Nothing runs between
/// clicks, apart from the optional one-shot timer that hides again.
final class MenuBarHiderService: NSObject, ObservableObject {
    static let shared = MenuBarHiderService()

    @Published private(set) var isCollapsed = false
    /// True while the divider sits right of the arrow, where collapsing
    /// would push the arrow itself away.
    @Published private(set) var dividerMisplaced = false

    private var arrowItem: NSStatusItem?
    private var dividerItem: NSStatusItem?
    private var autoHideWork: DispatchWorkItem?

    private static let dividerWidth: CGFloat = 12
    private static let collapsedWidth: CGFloat = 10_000
    private static var loaded = false

    private override init() { super.init() }

    static func syncWithPreferences() {
        let wanted = AppFeature.menuBarHider.isAvailable
            && UserDefaults.standard.bool(forKey: DefaultsKey.menuBarHiderEnabled)
        if wanted {
            loaded = true
            shared.install()
        } else if loaded {
            shared.remove()
        }
    }

    /// A reopen from Spotlight or Finder brings hidden icons back first, so
    /// the app's own icon can be found. True when something was revealed.
    @discardableResult
    static func revealForReopen() -> Bool {
        guard loaded, shared.isCollapsed else { return false }
        shared.expand()
        return true
    }

    func toggle() {
        isCollapsed ? expand() : collapse()
    }

    func collapse() {
        guard let dividerItem, arrowItem != nil else { return }
        guard dividerIsLeftOfArrow() else {
            dividerMisplaced = true
            return
        }
        dividerMisplaced = false
        dividerItem.length = Self.collapsedWidth
        isCollapsed = true
        updateArrow()
    }

    func expand() {
        autoHideWork?.cancel()
        autoHideWork = nil
        dividerItem?.length = Self.dividerWidth
        isCollapsed = false
        updateArrow()
        scheduleAutoHide()
    }

    // MARK: Items

    private func install() {
        guard arrowItem == nil else { return }
        // New items land left of existing ones, so the divider, made second,
        // starts on the arrow's left.
        let arrow = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        arrow.autosaveName = "MacUtilsSuiteHiderArrow"
        arrow.behavior = []
        if let button = arrow.button {
            button.target = self
            button.action = #selector(arrowClicked(_:))
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
            button.setAccessibilityLabel(MenuBarHiderStrings.localized(L10n.shared.language).title)
        }
        arrowItem = arrow

        let divider = NSStatusBar.system.statusItem(withLength: Self.dividerWidth)
        divider.autosaveName = "MacUtilsSuiteHiderDivider"
        divider.behavior = []
        if let button = divider.button {
            button.image = Self.dividerImage()
            button.imagePosition = .imageOnly
            button.appearsDisabled = true
            button.setAccessibilityElement(false)
        }
        dividerItem = divider
        isCollapsed = false
        updateArrow()
        if UserDefaults.standard.bool(forKey: DefaultsKey.menuBarHiderStartHidden) {
            // Placement settles a moment after the items appear.
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in self?.collapse() }
        }
    }

    private func remove() {
        autoHideWork?.cancel()
        autoHideWork = nil
        if let dividerItem {
            dividerItem.length = Self.dividerWidth
            NSStatusBar.system.removeStatusItem(dividerItem)
        }
        if let arrowItem { NSStatusBar.system.removeStatusItem(arrowItem) }
        dividerItem = nil
        arrowItem = nil
        isCollapsed = false
    }

    @objc private func arrowClicked(_ sender: NSStatusBarButton) {
        if NSApp.currentEvent?.type == .rightMouseUp {
            SettingsRouter.shared.request(AppFeature.menuBarHider.settingsDestination,
                                          sidebarFeature: .menuBarHider)
            appDelegate()?.openSettingsWindow()
            return
        }
        toggle()
    }

    private func updateArrow() {
        guard let button = arrowItem?.button else { return }
        let name = isCollapsed ? "chevron.compact.left" : "chevron.compact.right"
        let image = NSImage(systemSymbolName: name, accessibilityDescription: nil)
        image?.isTemplate = true
        button.image = image
        let text = MenuBarHiderStrings.localized(L10n.shared.language)
        button.toolTip = isCollapsed ? text.showNow : text.hideNow
    }

    private func dividerIsLeftOfArrow() -> Bool {
        guard let divider = dividerItem?.button?.window?.frame,
              let arrow = arrowItem?.button?.window?.frame else { return false }
        return divider.minX < arrow.minX
    }

    private func scheduleAutoHide() {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: DefaultsKey.menuBarHiderAutoHide) else { return }
        let delay = max(3, defaults.integer(forKey: DefaultsKey.menuBarHiderDelay))
        let work = DispatchWorkItem { [weak self] in
            guard let self, !self.isCollapsed else { return }
            self.collapse()
        }
        autoHideWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(delay), execute: work)
    }

    private static func dividerImage() -> NSImage {
        let size = NSSize(width: 2, height: 14)
        let image = NSImage(size: size, flipped: false) { rect in
            NSColor.black.withAlphaComponent(0.55).setFill()
            NSBezierPath(roundedRect: rect, xRadius: 1, yRadius: 1).fill()
            return true
        }
        image.isTemplate = true
        return image
    }
}
