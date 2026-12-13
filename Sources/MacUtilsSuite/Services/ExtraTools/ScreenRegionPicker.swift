// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import Carbon.HIToolbox
import SwiftUI

/// The area picker behind Translate from screen and the floating window: the
/// display under the pointer dims, a drag draws the area, and letting go hands
/// it back. Esc, a right click or a click without a drag cancels. Nothing stays
/// in memory after it closes.
final class ScreenRegionPicker {
    struct Selection {
        /// AppKit screen coordinates, bottom-left origin.
        let rect: CGRect
        let screen: NSScreen

        /// The same area in window server coordinates, top-left origin, the
        /// space window frames and captures use.
        var globalTopLeftRect: CGRect {
            let mainHeight = NSScreen.screens.first?.frame.maxY ?? screen.frame.maxY
            return CGRect(x: rect.minX, y: mainHeight - rect.maxY, width: rect.width, height: rect.height)
        }

        /// The area in the display's own pixels from its top-left corner, the
        /// form the capture engine asks for.
        var displayPixelRect: CGRect {
            let scale = screen.backingScaleFactor
            return CGRect(x: (rect.minX - screen.frame.minX) * scale,
                          y: (screen.frame.maxY - rect.maxY) * scale,
                          width: rect.width * scale,
                          height: rect.height * scale)
        }
    }

    private static var active: ScreenRegionPicker?

    private var panel: PickerPanel?
    private var completion: ((Selection?) -> Void)?
    private var escapeMonitor: Any?
    private var previousApp: NSRunningApplication?

    /// One picker at a time: a second request cancels the first.
    static func pick(hint: String, completion: @escaping (Selection?) -> Void) {
        active?.finish(nil)
        let picker = ScreenRegionPicker()
        active = picker
        picker.begin(hint: hint, completion: completion)
    }

    static var isActive: Bool { active != nil }

    private func begin(hint: String, completion: @escaping (Selection?) -> Void) {
        self.completion = completion
        let mouse = NSEvent.mouseLocation
        guard let screen = NSScreen.screens.first(where: { NSMouseInRect(mouse, $0.frame, false) })
                ?? NSScreen.main else {
            finish(nil)
            return
        }
        let panel = PickerPanel(contentRect: screen.frame,
                                styleMask: [.borderless, .nonactivatingPanel],
                                backing: .buffered, defer: false)
        panel.level = .screenSaver
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.isReleasedWhenClosed = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        let view = PickerView(frame: NSRect(origin: .zero, size: screen.frame.size), hint: hint)
        view.onFinish = { [weak self, weak panel] viewRect in
            guard let self else { return }
            guard let viewRect, let panel else {
                self.finish(nil)
                return
            }
            // The view is flipped: its top is the panel's top.
            let rect = CGRect(x: panel.frame.minX + viewRect.minX,
                              y: panel.frame.maxY - viewRect.maxY,
                              width: viewRect.width, height: viewRect.height)
            self.finish(Selection(rect: rect, screen: screen))
        }
        panel.contentView = view
        self.panel = panel
        // The crosshair and the keys only reach a window of the active app.
        previousApp = NSWorkspace.shared.frontmostApplication
        NSApp.activate(ignoringOtherApps: true)
        panel.makeKeyAndOrderFront(nil)
        panel.makeFirstResponder(view)
        escapeMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard event.keyCode == UInt16(kVK_Escape) else { return }
            self?.finish(nil)
        }
    }

    private func finish(_ selection: Selection?) {
        if let escapeMonitor { NSEvent.removeMonitor(escapeMonitor) }
        escapeMonitor = nil
        panel?.orderOut(nil)
        panel?.contentView = nil
        panel = nil
        if Self.active === self { Self.active = nil }
        // Give the keyboard back to the app the person was using, unless the
        // result is about to open a window of its own.
        if selection == nil, let previousApp, previousApp.processIdentifier != getpid() {
            previousApp.activate(options: [])
        }
        previousApp = nil
        let completion = self.completion
        self.completion = nil
        completion?(selection)
    }

    /// The app the person was in before the picker took the keyboard.
    static func returnFocus(to app: NSRunningApplication?) {
        guard let app, app.processIdentifier != getpid() else { return }
        app.activate(options: [])
    }
}

private final class PickerPanel: OverlayPanel {
    override var canBecomeKey: Bool { true }
}

/// Dims the display, cuts the selection out of the dim and writes its size
/// beside it. Flipped, so the drag maths reads top to bottom like the screen.
private final class PickerView: NSView {
    var onFinish: ((CGRect?) -> Void)?
    private let hint: String
    private var start: CGPoint?
    private var current: CGPoint?

    init(frame: NSRect, hint: String) {
        self.hint = hint
        super.init(frame: frame)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override var acceptsFirstResponder: Bool { true }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func resetCursorRects() {
        addCursorRect(bounds, cursor: .crosshair)
    }

    private var selection: CGRect? {
        guard let start, let current else { return nil }
        return CGRect(x: min(start.x, current.x), y: min(start.y, current.y),
                      width: abs(current.x - start.x), height: abs(current.y - start.y))
    }

    override func mouseDown(with event: NSEvent) {
        start = convert(event.locationInWindow, from: nil)
        current = start
        needsDisplay = true
    }

    override func mouseDragged(with event: NSEvent) {
        current = convert(event.locationInWindow, from: nil)
        needsDisplay = true
    }

    override func mouseUp(with event: NSEvent) {
        current = convert(event.locationInWindow, from: nil)
        guard let rect = selection, rect.width >= 8, rect.height >= 8 else {
            onFinish?(nil)
            return
        }
        onFinish?(rect)
    }

    override func rightMouseDown(with event: NSEvent) {
        onFinish?(nil)
    }

    override func keyDown(with event: NSEvent) {
        if event.keyCode == UInt16(kVK_Escape) {
            onFinish?(nil)
        } else {
            super.keyDown(with: event)
        }
    }

    override func draw(_ dirtyRect: NSRect) {
        NSColor.black.withAlphaComponent(0.32).setFill()
        bounds.fill()
        if let rect = selection {
            NSColor.clear.setFill()
            rect.fill(using: .copy)
            let outline = NSBezierPath(rect: rect.insetBy(dx: -0.5, dy: -0.5))
            outline.lineWidth = 1.5
            NSColor(Brand.accent).setStroke()
            outline.stroke()
            drawBadge("\(Int(rect.width.rounded())) × \(Int(rect.height.rounded()))",
                      below: rect)
        } else {
            drawHint()
        }
    }

    private func drawHint() {
        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 14, weight: .medium),
            .foregroundColor: NSColor.white,
        ]
        let text = NSAttributedString(string: hint, attributes: attributes)
        let size = text.size()
        let box = CGRect(x: bounds.midX - size.width / 2 - 16, y: 64,
                         width: size.width + 32, height: size.height + 16)
        NSColor.black.withAlphaComponent(0.6).setFill()
        NSBezierPath(roundedRect: box, xRadius: 10, yRadius: 10).fill()
        text.draw(at: CGPoint(x: box.minX + 16, y: box.minY + 8))
    }

    private func drawBadge(_ label: String, below rect: CGRect) {
        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 11, weight: .semibold),
            .foregroundColor: NSColor.white,
        ]
        let text = NSAttributedString(string: label, attributes: attributes)
        let size = text.size()
        var origin = CGPoint(x: rect.minX, y: rect.maxY + 6)
        if origin.y + size.height + 6 > bounds.maxY { origin.y = rect.minY - size.height - 12 }
        let box = CGRect(x: origin.x, y: origin.y, width: size.width + 12, height: size.height + 6)
        NSColor(Brand.accent).setFill()
        NSBezierPath(roundedRect: box, xRadius: 5, yRadius: 5).fill()
        text.draw(at: CGPoint(x: box.minX + 6, y: box.minY + 3))
    }

    override var isFlipped: Bool { true }
}
