// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import Carbon.HIToolbox
import SwiftUI

/// The screen ruler: a clear sheet over the display under the pointer with
/// guide lines that follow it. A drag measures width, height and the straight
/// distance; ⌘C copies the last measurement and Esc closes. It only draws, so
/// it needs no permission, and it is gone from memory once closed.
final class ScreenRulerService: ObservableObject {
    static let shared = ScreenRulerService()
    private(set) static var isLoaded = false

    @Published private(set) var shortcutRegistrationFailed = false

    private let hotkey = QuickToolHotkey(id: 91)
    private var panel: RulerPanel?
    private var escapeMonitor: Any?
    private var previousApp: NSRunningApplication?

    private init() {
        Self.isLoaded = true
        hotkey.onPress = { [weak self] in self?.toggle() }
    }

    static func syncWithPreferences() {
        guard AppFeature.screenRuler.isAvailable || isLoaded else { return }
        shared.sync()
    }

    private func sync() {
        let available = AppFeature.screenRuler.isAvailable
        let role = GlobalShortcutRole.screenRuler
        let enabled = available
            && UserDefaults.standard.bool(forKey: DefaultsKey.screenRulerShortcutEnabled)
        shortcutRegistrationFailed = !hotkey.sync(enabled: enabled, shortcut: role.savedShortcut,
                                                  storageKey: role.storageKey)
        if !available { close() }
    }

    func toggle() {
        panel == nil ? show() : close()
    }

    func show() {
        guard AppFeature.screenRuler.isAvailable, panel == nil else { return }
        let mouse = NSEvent.mouseLocation
        guard let screen = NSScreen.screens.first(where: { NSMouseInRect(mouse, $0.frame, false) })
                ?? NSScreen.main else { return }
        let strings = ScreenRulerStrings.localized(L10n.shared.language)
        let unit = ScreenRulerUnit.sanitized(UserDefaults.standard.string(forKey: DefaultsKey.screenRulerUnit))
        let panel = RulerPanel(contentRect: screen.frame,
                               styleMask: [.borderless, .nonactivatingPanel],
                               backing: .buffered, defer: false)
        panel.level = .screenSaver
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.isReleasedWhenClosed = false
        panel.acceptsMouseMovedEvents = true
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        let view = RulerView(frame: NSRect(origin: .zero, size: screen.frame.size),
                             hint: strings.hint,
                             scale: unit == .pixels ? screen.backingScaleFactor : 1)
        view.onClose = { [weak self] in self?.close() }
        view.onCopy = { text in
            let pasteboard = NSPasteboard.general
            pasteboard.clearContents()
            pasteboard.setString(text, forType: .string)
            QuickToolHUD.show(icon: "ruler", message: strings.copied)
        }
        panel.contentView = view
        self.panel = panel
        previousApp = NSWorkspace.shared.frontmostApplication
        NSApp.activate(ignoringOtherApps: true)
        panel.makeKeyAndOrderFront(nil)
        panel.makeFirstResponder(view)
        view.updatePointer(panel.mouseLocationOutsideOfEventStream)
        escapeMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard event.keyCode == UInt16(kVK_Escape) else { return }
            self?.close()
        }
    }

    func close() {
        if let escapeMonitor { NSEvent.removeMonitor(escapeMonitor) }
        escapeMonitor = nil
        guard let panel else { return }
        panel.orderOut(nil)
        panel.contentView = nil
        self.panel = nil
        ScreenRegionPicker.returnFocus(to: previousApp)
        previousApp = nil
    }
}

private final class RulerPanel: OverlayPanel {
    override var canBecomeKey: Bool { true }
}

private final class RulerView: NSView {
    var onClose: (() -> Void)?
    var onCopy: ((String) -> Void)?
    private let hint: String
    private let scale: CGFloat
    private var pointer: CGPoint?
    private var start: CGPoint?
    private var end: CGPoint?
    private var tracking: NSTrackingArea?
    private let accent = NSColor(Brand.accent)

    init(frame: NSRect, hint: String, scale: CGFloat) {
        self.hint = hint
        self.scale = scale
        super.init(frame: frame)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override var isFlipped: Bool { true }
    override var acceptsFirstResponder: Bool { true }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let tracking { removeTrackingArea(tracking) }
        let area = NSTrackingArea(rect: bounds,
                                  options: [.mouseMoved, .activeAlways, .inVisibleRect, .cursorUpdate],
                                  owner: self, userInfo: nil)
        addTrackingArea(area)
        tracking = area
    }

    override func cursorUpdate(with event: NSEvent) {
        NSCursor.crosshair.set()
    }

    func updatePointer(_ windowPoint: CGPoint) {
        pointer = convert(windowPoint, from: nil)
        needsDisplay = true
    }

    override func mouseMoved(with event: NSEvent) {
        updatePointer(event.locationInWindow)
    }

    override func mouseDown(with event: NSEvent) {
        let point = snapped(convert(event.locationInWindow, from: nil))
        start = point
        end = point
        pointer = point
        needsDisplay = true
    }

    override func mouseDragged(with event: NSEvent) {
        var point = snapped(convert(event.locationInWindow, from: nil))
        // Shift keeps the line straight, along whichever side is longer.
        if event.modifierFlags.contains(.shift), let start {
            if abs(point.x - start.x) > abs(point.y - start.y) { point.y = start.y } else { point.x = start.x }
        }
        end = point
        pointer = point
        needsDisplay = true
    }

    override func rightMouseDown(with event: NSEvent) {
        onClose?()
    }

    override func keyDown(with event: NSEvent) {
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        if event.keyCode == UInt16(kVK_Escape) {
            onClose?()
        } else if flags == .command, event.charactersIgnoringModifiers?.lowercased() == "c" {
            if let measurement { onCopy?(ScreenRulerSupport.clipboardText(measurement)) }
        } else {
            super.keyDown(with: event)
        }
    }

    /// Points land on whole points, the grid the interface is laid out on.
    private func snapped(_ point: CGPoint) -> CGPoint {
        CGPoint(x: point.x.rounded(), y: point.y.rounded())
    }

    private var measurement: ScreenRulerSupport.Measurement? {
        guard let start, let end, start != end else { return nil }
        return ScreenRulerSupport.measurement(from: start, to: end, scale: scale)
    }

    override func draw(_ dirtyRect: NSRect) {
        NSColor.black.withAlphaComponent(0.06).setFill()
        bounds.fill()

        if let pointer {
            accent.withAlphaComponent(0.55).setStroke()
            let guides = NSBezierPath()
            guides.move(to: CGPoint(x: pointer.x + 0.5, y: bounds.minY))
            guides.line(to: CGPoint(x: pointer.x + 0.5, y: bounds.maxY))
            guides.move(to: CGPoint(x: bounds.minX, y: pointer.y + 0.5))
            guides.line(to: CGPoint(x: bounds.maxX, y: pointer.y + 0.5))
            guides.lineWidth = 1
            guides.setLineDash([4, 3], count: 2, phase: 0)
            guides.stroke()
            if measurement == nil {
                let x = Int((pointer.x * scale).rounded())
                let y = Int((pointer.y * scale).rounded())
                badge("\(x), \(y)", at: CGPoint(x: pointer.x + 12, y: pointer.y + 12))
            }
        }

        if let start, let end, let measurement {
            let rect = CGRect(x: min(start.x, end.x), y: min(start.y, end.y),
                              width: abs(end.x - start.x), height: abs(end.y - start.y))
            accent.withAlphaComponent(0.14).setFill()
            rect.fill()
            accent.setStroke()
            let outline = NSBezierPath(rect: rect.insetBy(dx: 0.5, dy: 0.5))
            outline.lineWidth = 1
            outline.stroke()
            let diagonal = NSBezierPath()
            diagonal.move(to: start)
            diagonal.line(to: end)
            diagonal.lineWidth = 1.5
            diagonal.stroke()
            let label = ScreenRulerSupport.label(measurement)
                + (measurement.width > 0 && measurement.height > 0 ? "   ↗ \(measurement.distance)" : "")
            badge(label, at: CGPoint(x: rect.minX, y: rect.maxY + 8))
        }

        hintBadge()
    }

    private func badge(_ text: String, at origin: CGPoint) {
        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .semibold),
            .foregroundColor: NSColor.white,
        ]
        let string = NSAttributedString(string: text, attributes: attributes)
        let size = string.size()
        var box = CGRect(x: origin.x, y: origin.y, width: size.width + 14, height: size.height + 8)
        if box.maxX > bounds.maxX - 8 { box.origin.x = bounds.maxX - 8 - box.width }
        if box.maxY > bounds.maxY - 8 { box.origin.y = origin.y - box.height - 28 }
        accent.setFill()
        NSBezierPath(roundedRect: box, xRadius: 6, yRadius: 6).fill()
        string.draw(at: CGPoint(x: box.minX + 7, y: box.minY + 4))
    }

    private func hintBadge() {
        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 12, weight: .medium),
            .foregroundColor: NSColor.white,
        ]
        let string = NSAttributedString(string: hint, attributes: attributes)
        let size = string.size()
        let box = CGRect(x: bounds.midX - size.width / 2 - 14, y: 48,
                         width: size.width + 28, height: size.height + 12)
        NSColor.black.withAlphaComponent(0.55).setFill()
        NSBezierPath(roundedRect: box, xRadius: box.height / 2, yRadius: box.height / 2).fill()
        string.draw(at: CGPoint(x: box.minX + 14, y: box.minY + 6))
    }
}
