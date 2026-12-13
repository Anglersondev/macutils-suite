// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import CoreMedia
import IOSurface
import ScreenCaptureKit
import SwiftUI

/// The floating window: a live piece of another window, kept above everything
/// in a small window of its own. The piece is read straight from the window it
/// belongs to, so it keeps playing even while that window is covered. Up to
/// three at a time; each one stops its capture the moment it closes.
final class FloatingWindowService: ObservableObject {
    static let shared = FloatingWindowService()
    private(set) static var isLoaded = false

    @Published private(set) var shortcutRegistrationFailed = false
    @Published private(set) var openCount = 0

    private let hotkey = QuickToolHotkey(id: 93)
    private var controllers: [FloatingWindowController] = []

    private init() {
        Self.isLoaded = true
        hotkey.onPress = { [weak self] in self?.start() }
    }

    static func syncWithPreferences() {
        guard AppFeature.floatingWindow.isAvailable || isLoaded else { return }
        shared.sync()
    }

    private func sync() {
        let available = AppFeature.floatingWindow.isAvailable
        let role = GlobalShortcutRole.floatingWindow
        let enabled = available
            && UserDefaults.standard.bool(forKey: DefaultsKey.floatingWindowShortcutEnabled)
        shortcutRegistrationFailed = !hotkey.sync(enabled: enabled, shortcut: role.savedShortcut,
                                                  storageKey: role.storageKey)
        if !available { closeAll() }
    }

    func start() {
        guard AppFeature.floatingWindow.isAvailable else { return }
        let strings = FloatingWindowStrings.localized(L10n.shared.language)
        guard Permissions.shared.screenRecording else {
            Permissions.shared.requestScreenRecording()
            return
        }
        guard controllers.count < FloatingWindowSupport.maximumWindows else {
            QuickToolHUD.show(icon: "pip", message: strings.limit)
            return
        }
        ScreenRegionPicker.pick(hint: strings.selectHint) { [weak self] selection in
            guard let self, let selection else { return }
            self.open(selection)
        }
    }

    func closeAll() {
        let all = controllers
        controllers = []
        openCount = 0
        all.forEach { $0.close() }
    }

    private func open(_ selection: ScreenRegionPicker.Selection) {
        let area = selection.globalTopLeftRect
        let target = Self.window(under: area)
        let frameRate = FloatingWindowSupport.sanitizedFrameRate(
            UserDefaults.standard.integer(forKey: DefaultsKey.floatingWindowFrameRate))
        let scale = selection.screen.backingScaleFactor
        Task { @MainActor [weak self] in
            guard let content = try? await SCShareableContent.excludingDesktopWindows(
                false, onScreenWindowsOnly: true) else {
                self?.fail()
                return
            }
            let filter: SCContentFilter
            let sourceRect: CGRect
            if let target,
               let window = content.windows.first(where: { $0.windowID == target.id }),
               let crop = FloatingWindowSupport.crop(selection: area, windowFrame: target.frame) {
                // The window on its own, so whatever covers it later stays out.
                filter = SCContentFilter(desktopIndependentWindow: window)
                sourceRect = crop
            } else if let display = content.displays.first(where: { $0.displayID == selection.screen.displayID }) {
                let own = content.applications.filter { $0.processID == getpid() }
                filter = SCContentFilter(display: display, excludingApplications: own, exceptingWindows: [])
                let frame = selection.screen.frame
                sourceRect = CGRect(x: selection.rect.minX - frame.minX,
                                    y: frame.maxY - selection.rect.maxY,
                                    width: selection.rect.width,
                                    height: selection.rect.height).integral
            } else {
                self?.fail()
                return
            }
            guard let self, AppFeature.floatingWindow.isAvailable else { return }
            let controller = FloatingWindowController(filter: filter, sourceRect: sourceRect,
                                                      scale: scale, frameRate: frameRate,
                                                      frame: selection.rect,
                                                      closeTitle: FloatingWindowStrings
                                                        .localized(L10n.shared.language).close)
            controller.onClose = { [weak self, weak controller] in
                guard let self, let controller else { return }
                self.controllers.removeAll { $0 === controller }
                self.openCount = self.controllers.count
            }
            controller.onFailure = { [weak self] in self?.fail() }
            self.controllers.append(controller)
            self.openCount = self.controllers.count
            controller.start()
        }
    }

    private func fail() {
        QuickToolHUD.show(icon: "exclamationmark.triangle",
                          message: FloatingWindowStrings.localized(L10n.shared.language).failed)
    }

    /// The front-most ordinary window under the middle of the area, from the
    /// window server's own list, which runs front to back.
    private static func window(under area: CGRect) -> (id: CGWindowID, frame: CGRect)? {
        guard let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements],
                                                    kCGNullWindowID) as? [[String: Any]] else { return nil }
        let center = CGPoint(x: area.midX, y: area.midY)
        let own = getpid()
        for entry in list {
            guard (entry[kCGWindowLayer as String] as? Int) == 0,
                  let pid = entry[kCGWindowOwnerPID as String] as? Int32, pid != own,
                  let number = entry[kCGWindowNumber as String] as? Int,
                  let bounds = entry[kCGWindowBounds as String] as? NSDictionary,
                  let frame = CGRect(dictionaryRepresentation: bounds as CFDictionary),
                  frame.contains(center) else { continue }
            if let alpha = entry[kCGWindowAlpha as String] as? Double, alpha <= 0.01 { continue }
            return (CGWindowID(number), frame)
        }
        return nil
    }
}

// MARK: - One floating window

private final class FloatingWindowController: NSObject, SCStreamOutput, SCStreamDelegate, NSWindowDelegate {
    var onClose: (() -> Void)?
    var onFailure: (() -> Void)?

    private let filter: SCContentFilter
    private let configuration: SCStreamConfiguration
    private let panel: FloatingPanel
    private let surfaceView: FloatingSurfaceView
    private var stream: SCStream?
    private let queue = DispatchQueue(label: "dev.anglerson.macutilssuite.floating-window", qos: .userInteractive)
    private var closed = false

    /// The largest side the capture is asked for. Bigger only costs memory:
    /// the window is small by nature.
    private static let maximumPixelSide: CGFloat = 1600

    init(filter: SCContentFilter, sourceRect: CGRect, scale: CGFloat, frameRate: Int,
         frame: CGRect, closeTitle: String) {
        self.filter = filter
        let configuration = SCStreamConfiguration()
        let shrink = min(1, Self.maximumPixelSide / max(sourceRect.width * scale, sourceRect.height * scale, 1))
        configuration.sourceRect = sourceRect
        configuration.width = max(2, Int((sourceRect.width * scale * shrink).rounded()))
        configuration.height = max(2, Int((sourceRect.height * scale * shrink).rounded()))
        configuration.minimumFrameInterval = CMTime(value: 1, timescale: CMTimeScale(frameRate))
        configuration.queueDepth = 3
        configuration.showsCursor = false
        configuration.pixelFormat = kCVPixelFormatType_32BGRA
        configuration.colorSpaceName = CGColorSpace.sRGB
        self.configuration = configuration

        let panel = FloatingPanel(contentRect: frame,
                                  styleMask: [.borderless, .nonactivatingPanel, .resizable],
                                  backing: .buffered, defer: false)
        panel.level = .floating
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.isReleasedWhenClosed = false
        panel.isMovableByWindowBackground = true
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        panel.contentAspectRatio = sourceRect.size
        panel.minSize = CGSize(width: 80, height: 80 * sourceRect.height / max(sourceRect.width, 1))
        self.panel = panel
        surfaceView = FloatingSurfaceView(frame: CGRect(origin: .zero, size: frame.size), closeTitle: closeTitle)
        super.init()
        surfaceView.autoresizingMask = [.width, .height]
        surfaceView.onClose = { [weak self] in self?.close() }
        panel.contentView = surfaceView
        panel.delegate = self
    }

    func start() {
        panel.orderFrontRegardless()
        let stream = SCStream(filter: filter, configuration: configuration, delegate: self)
        do {
            try stream.addStreamOutput(self, type: .screen, sampleHandlerQueue: queue)
        } catch {
            fail()
            return
        }
        self.stream = stream
        stream.startCapture { [weak self] error in
            guard error != nil else { return }
            DispatchQueue.main.async { self?.fail() }
        }
    }

    private func fail() {
        guard !closed else { return }
        close()
        onFailure?()
    }

    func close() {
        guard !closed else { return }
        closed = true
        if let stream {
            try? stream.removeStreamOutput(self, type: .screen)
            stream.stopCapture { _ in }
        }
        stream = nil
        panel.delegate = nil
        panel.orderOut(nil)
        panel.contentView = nil
        onClose?()
    }

    // MARK: SCStreamOutput

    func stream(_ stream: SCStream, didOutputSampleBuffer sampleBuffer: CMSampleBuffer, of type: SCStreamOutputType) {
        guard type == .screen, sampleBuffer.isValid,
              let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer),
              let surface = CVPixelBufferGetIOSurface(pixelBuffer)?.takeUnretainedValue() else { return }
        DispatchQueue.main.async { [weak self] in
            guard let self, !self.closed else { return }
            self.surfaceView.show(surface)
        }
    }

    // MARK: SCStreamDelegate

    /// The window it shows was closed, or the permission was taken away.
    func stream(_ stream: SCStream, didStopWithError error: Error) {
        DispatchQueue.main.async { [weak self] in self?.close() }
    }

    // MARK: NSWindowDelegate

    func windowWillClose(_ notification: Notification) {
        close()
    }
}

private final class FloatingPanel: OverlayPanel {
    override var canBecomeKey: Bool { true }
}

/// The live picture, rounded, with a close button that shows on hover.
private final class FloatingSurfaceView: NSView {
    var onClose: (() -> Void)?
    private let frameLayer = CALayer()
    private let closeButton: NSButton
    private var tracking: NSTrackingArea?

    init(frame: CGRect, closeTitle: String) {
        let image = NSImage(systemSymbolName: "xmark.circle.fill", accessibilityDescription: closeTitle)
            ?? NSImage()
        closeButton = NSButton(image: image, target: nil, action: nil)
        super.init(frame: frame)
        wantsLayer = true
        layer?.cornerRadius = 10
        layer?.cornerCurve = .continuous
        layer?.masksToBounds = true
        layer?.backgroundColor = NSColor.black.cgColor
        frameLayer.contentsGravity = .resizeAspect
        frameLayer.frame = bounds
        layer?.addSublayer(frameLayer)

        closeButton.isBordered = false
        closeButton.contentTintColor = .white
        closeButton.symbolConfiguration = NSImage.SymbolConfiguration(pointSize: 18, weight: .semibold)
        closeButton.toolTip = closeTitle
        closeButton.target = self
        closeButton.action = #selector(closePressed)
        closeButton.alphaValue = 0
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        addSubview(closeButton)
        NSLayoutConstraint.activate([
            closeButton.topAnchor.constraint(equalTo: topAnchor, constant: 6),
            closeButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -6),
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override var mouseDownCanMoveWindow: Bool { true }

    override func layout() {
        super.layout()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        frameLayer.frame = bounds
        CATransaction.commit()
    }

    func show(_ surface: IOSurfaceRef) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        frameLayer.contents = surface
        CATransaction.commit()
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let tracking { removeTrackingArea(tracking) }
        let area = NSTrackingArea(rect: bounds, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
                                  owner: self, userInfo: nil)
        addTrackingArea(area)
        tracking = area
    }

    override func mouseEntered(with event: NSEvent) {
        closeButton.animator().alphaValue = 1
    }

    override func mouseExited(with event: NSEvent) {
        closeButton.animator().alphaValue = 0
    }

    @objc private func closePressed() {
        onClose?()
    }
}
