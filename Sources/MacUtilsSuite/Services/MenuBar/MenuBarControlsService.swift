// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import Combine
import SwiftUI

/// One control the menu bar can hold, each backed by an installed feature.
enum MenuBarControl: String, CaseIterable, Identifiable {
    case keepAwake, mic, nightShift, volume, brightness, quickToggles

    var id: String { rawValue }

    var feature: AppFeature {
        switch self {
        case .keepAwake: return .keepAwake
        case .mic: return .micMute
        case .nightShift: return .nightShift
        case .volume: return .mixer
        case .brightness: return .brightness
        case .quickToggles: return .quickToggles
        }
    }

    var defaultsKey: String { "menuBarControl.\(rawValue)" }

    /// Switches flip on a click; the rest open their panel section.
    var isSwitch: Bool { self == .keepAwake || self == .mic || self == .nightShift }

    func title(_ strings: MenuBarControlsStrings) -> String {
        switch self {
        case .keepAwake: return strings.keepAwake
        case .mic: return strings.mic
        case .nightShift: return strings.nightShift
        case .volume: return strings.volume
        case .brightness: return strings.brightness
        case .quickToggles: return strings.quickToggles
        }
    }

    func symbol(on: Bool) -> String {
        switch self {
        case .keepAwake: return on ? "cup.and.saucer.fill" : "cup.and.saucer"
        case .mic: return on ? "mic.slash.fill" : "mic"
        case .nightShift: return on ? "moon.fill" : "moon"
        case .volume: return "speaker.wave.2"
        case .brightness: return "sun.max"
        case .quickToggles: return "switch.2"
        }
    }

    var isWanted: Bool {
        AppFeature.menuBarControls.isAvailable && feature.isAvailable
            && UserDefaults.standard.bool(forKey: defaultsKey)
    }
}

/// What a click on a control with a popover does. The popover is transient,
/// so the press itself can close it before the click arrives. Without the
/// memory of that, the click would open it straight back and the icon could
/// never close what it opened.
struct MenuBarPopoverClicks<Control: Equatable> {
    static var pressWindow: TimeInterval { 0.35 }
    private var lastClosed: (control: Control, uptime: TimeInterval)?

    mutating func noteClosed(_ control: Control, at uptime: TimeInterval) {
        lastClosed = (control, uptime)
    }

    /// True when the click opens the control, false when it only closes it.
    mutating func opens(_ control: Control, shown: Control?, at uptime: TimeInterval) -> Bool {
        defer { lastClosed = nil }
        if let shown { return shown != control }
        guard let lastClosed, lastClosed.control == control else { return true }
        return uptime - lastClosed.uptime > Self.pressWindow
    }
}

/// Menu bar controls. One status item per control the user turned on, made
/// only while wanted. Switches redraw from their service's published state;
/// the others build their panel section in a popover on click and drop it
/// when the popover closes, so nothing stays in memory between uses.
final class MenuBarControlsService: NSObject, NSPopoverDelegate {
    static let shared = MenuBarControlsService()

    private var items: [MenuBarControl: NSStatusItem] = [:]
    private var observers: [MenuBarControl: AnyCancellable] = [:]
    private var popover: NSPopover?
    private var popoverControl: MenuBarControl?
    private var popoverClicks = MenuBarPopoverClicks<MenuBarControl>()
    /// Set once the service exists, so feature changes can skip it until then.
    private(set) static var isLoaded = false

    private override init() {
        super.init()
        Self.isLoaded = true
    }

    func syncWithPreferences() {
        for control in MenuBarControl.allCases {
            if control.isWanted {
                install(control)
            } else {
                remove(control)
            }
        }
    }

    private func install(_ control: MenuBarControl) {
        guard items[control] == nil else { return }
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.autosaveName = "MacUtilsSuiteControl.\(control.rawValue)"
        if let button = item.button {
            button.target = self
            button.action = #selector(clicked(_:))
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
            button.identifier = NSUserInterfaceItemIdentifier(control.rawValue)
        }
        items[control] = item
        observe(control)
        redraw(control)
    }

    private func remove(_ control: MenuBarControl) {
        observers[control] = nil
        guard let item = items.removeValue(forKey: control) else { return }
        if popoverControl == control { popover?.performClose(nil) }
        NSStatusBar.system.removeStatusItem(item)
    }

    private func observe(_ control: MenuBarControl) {
        // The tooltip and the VoiceOver label follow the app's language.
        let language = L10n.shared.$language.map { _ in () }
        let state: AnyPublisher<Void, Never>
        switch control {
        case .keepAwake: state = KeepAwakeManager.shared.$isActive.map { _ in () }.eraseToAnyPublisher()
        case .mic: state = MicMuteService.shared.$isMuted.map { _ in () }.eraseToAnyPublisher()
        case .nightShift: state = NightShiftService.shared.$isOn.map { _ in () }.eraseToAnyPublisher()
        case .volume, .brightness, .quickToggles: state = Empty().eraseToAnyPublisher()
        }
        observers[control] = state.merge(with: language)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in self?.redraw(control) }
    }

    private func isOn(_ control: MenuBarControl) -> Bool {
        switch control {
        case .keepAwake: return KeepAwakeManager.shared.isActive
        case .mic: return MicMuteService.shared.isMuted
        case .nightShift: return NightShiftService.shared.isOn
        case .volume, .brightness, .quickToggles: return false
        }
    }

    private func redraw(_ control: MenuBarControl) {
        guard let button = items[control]?.button else { return }
        let image = NSImage(systemSymbolName: control.symbol(on: isOn(control)), accessibilityDescription: nil)
        image?.isTemplate = true
        button.image = image
        let title = control.title(MenuBarControlsStrings.localized(L10n.shared.language))
        button.toolTip = title
        button.setAccessibilityLabel(title)
    }

    @objc private func clicked(_ sender: NSStatusBarButton) {
        guard let raw = sender.identifier?.rawValue, let control = MenuBarControl(rawValue: raw),
              control.feature.isAvailable else { return }
        if NSApp.currentEvent?.type == .rightMouseUp {
            SettingsRouter.shared.request(AppFeature.menuBarControls.settingsDestination,
                                          sidebarFeature: .menuBarControls)
            appDelegate()?.openSettingsWindow()
            return
        }
        switch control {
        case .keepAwake:
            KeepAwakeManager.shared.toggle()
        case .mic:
            MicMuteService.shared.toggle()
        case .nightShift:
            let service = NightShiftService.shared
            service.refresh()
            service.setOn(!service.isOn)
        case .volume, .brightness, .quickToggles:
            togglePopover(for: control, from: sender)
        }
        redraw(control)
    }

    // MARK: Popover

    private func togglePopover(for control: MenuBarControl, from button: NSStatusBarButton) {
        let opens = popoverClicks.opens(control, shown: self.popover?.isShown == true ? popoverControl : nil,
                                        at: ProcessInfo.processInfo.systemUptime)
        // One popover at a time: another control's leaves for this one.
        self.popover?.close()
        guard opens else { return }
        let popover = NSPopover()
        popover.behavior = .transient
        popover.animates = false
        popover.delegate = self
        let host = NSHostingController(rootView: MenuBarControlPopoverView(control: control))
        host.sizingOptions = [.preferredContentSize]
        popover.contentViewController = host
        self.popover = popover
        popoverControl = control
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        popover.contentViewController?.view.window?.makeKey()
    }

    func popoverDidClose(_ notification: Notification) {
        guard let closed = notification.object as? NSPopover else { return }
        closed.contentViewController = nil
        // The notice for the previous popover can arrive after the next one
        // opened, and must not take that one down with it.
        guard closed === popover else { return }
        if let popoverControl {
            popoverClicks.noteClosed(popoverControl, at: ProcessInfo.processInfo.systemUptime)
        }
        popover = nil
        popoverControl = nil
    }
}

/// The control's own panel section, at panel width.
private struct MenuBarControlPopoverView: View {
    let control: MenuBarControl

    var body: some View {
        Group {
            switch control {
            case .volume: MixerSection(collapsible: false)
            case .brightness: BrightnessSection(collapsible: false)
            case .quickToggles: QuickTogglesSection(collapsible: false)
            case .keepAwake, .mic, .nightShift: EmptyView()
            }
        }
        .padding(12)
        .frame(width: 320)
    }
}
