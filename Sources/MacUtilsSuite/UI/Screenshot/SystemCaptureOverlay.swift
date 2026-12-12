// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import ImageIO
import QuickLookThumbnailing
import SwiftUI
import UniformTypeIdentifiers
import Vision
import VisionKit

/// The panel shown after a macOS screenshot or recording: a thumbnail that
/// drags as the file, and the actions people reach for next. It never takes
/// the keyboard unless clicked, and closes on its own unless the pointer is
/// over it.
final class SystemCaptureOverlayController: NSObject, NSWindowDelegate {
    private let url: URL
    private let temporary: SystemCaptureTemporaryFile?
    private let isVideo: Bool
    private let onExpand: (SystemCaptureOverlayController) -> Void
    private let onClose: (SystemCaptureOverlayController) -> Void
    private let model = SystemCaptureOverlayModel()
    private var panel: SystemCaptureOverlayPanel?
    private var expandedWindow: NSWindow?
    private var savePanel: NSSavePanel?
    private var dismissWork: DispatchWorkItem?
    private var pointerInside = false
    private var closed = false

    private static let size = CGSize(width: 300, height: 232)

    init(url: URL, temporary: SystemCaptureTemporaryFile?,
         onExpand: @escaping (SystemCaptureOverlayController) -> Void,
         onClose: @escaping (SystemCaptureOverlayController) -> Void) {
        self.url = url
        self.temporary = temporary
        self.isVideo = UTType(filenameExtension: url.pathExtension)?.conforms(to: .movie) == true
        self.onExpand = onExpand
        self.onClose = onClose
    }

    func show() {
        let view = SystemCaptureOverlayView(url: url, isVideo: isVideo, temporary: temporary, model: model,
                                            perform: { [weak self] action in self?.perform(action) },
                                            hover: { [weak self] inside in self?.hoverChanged(inside) })
        let panel = SystemCaptureOverlayPanel(contentRect: CGRect(origin: .zero, size: Self.size),
                                              styleMask: [.borderless, .nonactivatingPanel],
                                              backing: .buffered, defer: false)
        panel.contentViewController = NSHostingController(rootView: view)
        panel.isReleasedWhenClosed = false
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.hidesOnDeactivate = false
        panel.level = .statusBar
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient, .ignoresCycle]
        panel.setFrame(Self.frame(), display: false)
        self.panel = panel
        panel.alphaValue = 0
        panel.orderFrontRegardless()
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.15
            panel.animator().alphaValue = 1
        }
        model.loadThumbnail(for: url, scale: panel.backingScaleFactor)
        scheduleDismiss()
    }

    func close() {
        guard !closed else { return }
        closed = true
        dismissWork?.cancel()
        dismissWork = nil
        panel?.orderOut(nil)
        panel = nil
        if let window = expandedWindow {
            expandedWindow = nil
            window.delegate = nil
            window.close()
            WindowActivationPolicy.release()
        }
        onClose(self)
    }

    /// Bottom right of the screen under the pointer, like the system's own.
    private static func frame() -> CGRect {
        let mouse = NSEvent.mouseLocation
        let screen = NSScreen.screens.first { $0.frame.contains(mouse) } ?? NSScreen.main
        let visible = screen?.visibleFrame ?? CGRect(x: 0, y: 0, width: 1440, height: 900)
        return CGRect(x: visible.maxX - size.width - 16, y: visible.minY + 16,
                      width: size.width, height: size.height)
    }

    private func hoverChanged(_ inside: Bool) {
        pointerInside = inside
        if inside {
            dismissWork?.cancel()
            dismissWork = nil
        } else {
            scheduleDismiss()
        }
    }

    private func scheduleDismiss() {
        dismissWork?.cancel()
        let seconds = UserDefaults.standard.integer(forKey: DefaultsKey.systemCapturesDismissAfter)
        guard expandedWindow == nil, savePanel == nil, seconds > 0, !pointerInside, !model.working else { return }
        let work = DispatchWorkItem { [weak self] in self?.close() }
        dismissWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(seconds), execute: work)
    }

    // MARK: Actions

    private func perform(_ action: SystemCaptureAction) {
        switch action {
        case .expand:
            expand()
        case .copy:
            copyToPasteboard()
        case .copyText:
            copyText()
        case .save:
            save()
        case .edit:
            edit()
        case .pin:
            pin()
            close()
        case .airDrop:
            if temporary != nil, let image = NSImage(contentsOf: url) {
                NSSharingService(named: .sendViaAirDrop)?.perform(withItems: [image])
            } else if temporary == nil {
                NSSharingService(named: .sendViaAirDrop)?.perform(withItems: [url])
            }
        case .showInFinder:
            NSWorkspace.shared.activateFileViewerSelecting([url])
            close()
        case .delete:
            if temporary == nil { NSWorkspace.shared.recycle([url]) { _, _ in } }
            close()
        case .close:
            close()
        }
    }

    private func expand() {
        guard !closed, !isVideo, expandedWindow == nil else { return }
        let screen = panel?.screen ?? NSScreen.main
        let visible = screen?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1000, height: 700)
        let frame = Self.previewFrame(in: visible)
        let window = SystemCapturePreviewWindow(contentRect: frame,
                                                styleMask: [.titled, .closable, .resizable, .miniaturizable],
                                                backing: .buffered, defer: false, screen: screen)
        window.copySelection = { [weak self] in self?.copySelectedText() ?? false }
        window.title = url.lastPathComponent
        window.setFrame(frame, display: false)
        window.minSize = NSSize(width: 640, height: 420)
        // Full screen stays one click away on the green button, but the
        // preview opens as a window: a capture is checked, saved or thrown
        // away, and a whole screen for that buries everything behind it.
        window.collectionBehavior = .fullScreenPrimary
        window.isReleasedWhenClosed = false
        window.isRestorable = false
        window.delegate = self
        let host = NSHostingController(rootView: SystemCaptureExpandedView(
            model: model, imageName: url.lastPathComponent,
            perform: { [weak self] in self?.perform($0) }))
        host.sizingOptions = []
        window.contentViewController = host
        expandedWindow = window
        dismissWork?.cancel()
        dismissWork = nil
        panel?.orderOut(nil)
        panel = nil
        onExpand(self)
        WindowActivationPolicy.retain()
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)

        let pixels = Int(max(visible.width, visible.height) * (screen?.backingScaleFactor ?? 2))
        model.loadExpandedImage(for: url, maximumPixelSize: pixels)
    }

    /// About 1200 by 900 points, never more than 85% of the screen, centered.
    static func previewFrame(in visible: NSRect) -> NSRect {
        let width = min(1200, (visible.width * 0.85).rounded())
        let height = min(900, (visible.height * 0.85).rounded())
        return NSRect(x: (visible.midX - width / 2).rounded(), y: (visible.midY - height / 2).rounded(),
                      width: width, height: height)
    }

    func windowWillClose(_ notification: Notification) {
        guard let window = notification.object as? NSWindow, expandedWindow === window else { return }
        expandedWindow = nil
        WindowActivationPolicy.release()
        close()
    }

    private func copyToPasteboard() {
        if isVideo {
            let pasteboard = NSPasteboard.general
            pasteboard.clearContents()
            if pasteboard.writeObjects([url as NSURL]) {
                model.flash(.copy)
            } else {
                NSSound.beep()
            }
            return
        }

        // Browsers treat a file URL as an attachment even when the item also
        // contains image data. Publish image representations only.
        guard !model.working else { return }
        let source = url
        let changeCount = NSPasteboard.general.changeCount
        setWorking(true)
        // Copy owns the file through decoding even if the person closes the
        // preview before the pasteboard representations are ready.
        DispatchQueue.global(qos: .userInitiated).async {
            let payload = ScreenshotImageImport(url: source)?.decode().map {
                ScreenshotEditorController.clipboardPayload(
                    from: ScreenshotRenderer.Export(image: $0.image, scale: $0.scale))
            }
            DispatchQueue.main.async {
                if !self.closed { self.setWorking(false) }
                guard NSPasteboard.general.changeCount == changeCount else { return }
                if let payload, ScreenshotEditorController.copyClipboardPayload(payload) {
                    if !self.closed { self.model.flash(.copy) }
                } else {
                    NSSound.beep()
                }
            }
        }
    }

    @discardableResult
    private func copySelectedText() -> Bool {
        guard !model.selectedText.isEmpty else { return false }
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        guard pasteboard.setString(model.selectedText, forType: .string) else { return false }
        model.flash(.copyText)
        return true
    }

    private func copyText() {
        guard !model.working, !copySelectedText() else { return }
        let url = self.url
        let changeCount = NSPasteboard.general.changeCount
        setWorking(true)
        DispatchQueue.global(qos: .userInitiated).async {
            let text = Self.recognizeText(at: url)
            DispatchQueue.main.async {
                if !self.closed { self.setWorking(false) }
                guard NSPasteboard.general.changeCount == changeCount else { return }
                if let text, !text.isEmpty {
                    let pasteboard = NSPasteboard.general
                    pasteboard.clearContents()
                    pasteboard.setString(text, forType: .string)
                    if !self.closed { self.model.flash(.copyText) }
                } else if self.expandedWindow != nil {
                    self.model.noText = true
                } else if !self.closed {
                    QuickToolHUD.show(icon: "text.viewfinder", message: L10n.shared.s.ocrNoText)
                }
            }
        }
    }

    private func save() {
        guard !closed, !isVideo, !model.working, savePanel == nil else { return }
        dismissWork?.cancel()
        let panel = NSSavePanel()
        panel.nameFieldStringValue = url.lastPathComponent
        if let type = UTType(filenameExtension: url.pathExtension) { panel.allowedContentTypes = [type] }
        panel.directoryURL = (temporary?.originalURL ?? url).deletingLastPathComponent()
        savePanel = panel
        let standalone = expandedWindow == nil
        let finished: (NSApplication.ModalResponse) -> Void = { response in
            self.savePanel = nil
            if standalone { WindowActivationPolicy.release() }
            guard response == .OK, let destination = panel.url else {
                if !self.closed { self.scheduleDismiss() }
                return
            }
            if !self.closed { self.setWorking(true) }
            DispatchQueue.global(qos: .userInitiated).async {
                let saved: Bool
                do {
                    // Save encoded bytes without the native capture marker.
                    try SystemCaptureService.saveCapture(from: self.url, to: destination)
                    saved = true
                } catch {
                    saved = false
                }
                DispatchQueue.main.async {
                    if !self.closed {
                        self.setWorking(false)
                        if saved { self.model.flash(.save) }
                    }
                    if !saved { NSApp.presentError(CocoaError(.fileWriteUnknown)) }
                }
            }
        }
        if let window = expandedWindow {
            panel.beginSheetModal(for: window, completionHandler: finished)
        } else {
            WindowActivationPolicy.retain()
            NSApp.activate(ignoringOtherApps: true)
            panel.begin(completionHandler: finished)
        }
    }

    private func setWorking(_ working: Bool) {
        model.working = working
        if working { model.noText = false }
        scheduleDismiss()
    }

    private static func recognizeText(at url: URL) -> String? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { return nil }
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        request.automaticallyDetectsLanguage = true
        try? VNImageRequestHandler(cgImage: image).perform([request])
        return request.results?
            .compactMap { $0.topCandidates(1).first?.string }
            .joined(separator: "\n")
    }

    /// The suite's own editors when installed; otherwise the system's
    /// (Preview has markup, QuickTime Player trims).
    private func edit() {
        if isVideo {
            if AppFeature.screenRecorder.isAvailable {
                let url = self.url
                DispatchQueue.global(qos: .userInitiated).async {
                    let take = RecorderTakeStore.shared.importVideo(at: url)
                    DispatchQueue.main.async {
                        if let take, ScreenRecorderService.shared.openEditor(with: take) { return }
                        if let take { RecorderTakeStore.shared.delete(take) }
                        Self.open(url, with: "com.apple.QuickTimePlayerX")
                    }
                }
            } else {
                Self.open(url, with: "com.apple.QuickTimePlayerX")
            }
            close()
        } else if AppFeature.screenshot.isAvailable {
            ScreenshotService.shared.editImage(at: url, temporary: temporary)
            close()
        } else if temporary == nil {
            Self.open(url, with: "com.apple.Preview")
            close()
        }
    }

    private static func open(_ url: URL, with bundleID: String) {
        guard let app = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) else {
            NSWorkspace.shared.open(url)
            return
        }
        NSWorkspace.shared.open([url], withApplicationAt: app, configuration: NSWorkspace.OpenConfiguration())
    }

    private func pin() {
        guard let input = ScreenshotImageImport(url: url), let decoded = input.decode() else { return }
        ScreenshotPinController.shared.pin(image: decoded.image, scale: decoded.scale)
    }
}

enum SystemCaptureAction: Hashable {
    case expand, copy, copyText, save, edit, pin, airDrop, showInFinder, delete, close
}

final class SystemCaptureOverlayModel: ObservableObject {
    @Published var thumbnail: NSImage?
    @Published var expandedImage: NSImage?
    var selectedText = ""
    @Published var imageLoadFailed = false
    @Published var noText = false
    @Published var working = false
    /// The action that just finished, shown as a check for a moment.
    @Published var done: SystemCaptureAction?

    func loadThumbnail(for url: URL, scale: CGFloat) {
        let request = QLThumbnailGenerator.Request(fileAt: url, size: CGSize(width: 280, height: 158),
                                                   scale: scale, representationTypes: .thumbnail)
        QLThumbnailGenerator.shared.generateBestRepresentation(for: request) { [weak self] representation, _ in
            guard let image = representation?.nsImage else { return }
            DispatchQueue.main.async { self?.thumbnail = image }
        }
    }

    func loadExpandedImage(for url: URL, maximumPixelSize: Int) {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let options = [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceThumbnailMaxPixelSize: max(1, maximumPixelSize),
            ] as CFDictionary
            let image = CGImageSourceCreateWithURL(url as CFURL, nil).flatMap {
                CGImageSourceCreateThumbnailAtIndex($0, CGImageSourceGetPrimaryImageIndex($0), options)
            }
            DispatchQueue.main.async {
                guard let self else { return }
                if let image {
                    self.expandedImage = NSImage(cgImage: image, size: .zero)
                } else {
                    self.imageLoadFailed = true
                }
            }
        }
    }

    func flash(_ action: SystemCaptureAction) {
        done = action
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak self] in
            if self?.done == action { self?.done = nil }
        }
    }
}

private final class SystemCaptureOverlayPanel: OverlayPanel {
    override var canBecomeKey: Bool { true }
}

private struct SystemCaptureOverlayView: View {
    let url: URL
    let isVideo: Bool
    let temporary: SystemCaptureTemporaryFile?
    @ObservedObject var model: SystemCaptureOverlayModel
    let perform: (SystemCaptureAction) -> Void
    let hover: (Bool) -> Void
    @ObservedObject private var l10n = L10n.shared

    private var strings: SystemCaptureStrings { SystemCaptureStrings.localized(l10n.language) }

    var body: some View {
        VStack(spacing: 10) {
            ZStack(alignment: .topTrailing) {
                if isVideo {
                    thumbnail
                        .onDrag { dragProvider() }
                        .help(strings.dragHint)
                } else {
                    Button { perform(.expand) } label: { thumbnail }
                        .buttonStyle(.plain)
                        .help(SystemCaptureStrings.preview(l10n.language))
                        .accessibilityLabel(SystemCaptureStrings.preview(l10n.language))
                        .onDrag { dragProvider() }
                }
                Button { perform(.close) } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 9, weight: .bold))
                        .frame(width: 20, height: 20)
                        .background(.regularMaterial, in: Circle())
                }
                .buttonStyle(.plain)
                .padding(6)
                .help(strings.close)
                .accessibilityLabel(strings.close)
            }
            HStack(spacing: 4) {
                action(.copy, symbol: "doc.on.doc", title: strings.copy)
                if !isVideo {
                    action(.copyText, symbol: "text.viewfinder", title: strings.copyText)
                }
                if temporary == nil || AppFeature.screenshot.isAvailable {
                    action(.edit, symbol: isVideo ? "scissors" : "pencil.tip.crop.circle",
                           title: isVideo ? strings.editVideo : strings.edit)
                }
                if !isVideo {
                    action(.pin, symbol: "pin", title: strings.pin)
                }
                action(.airDrop, symbol: "dot.radiowaves.left.and.right", title: strings.airDrop)
                if temporary == nil { action(.showInFinder, symbol: "folder", title: strings.showInFinder) }
                if temporary != nil {
                    action(.save, symbol: "square.and.arrow.down", title: FeatureStrings.screenshot(l10n.language).saveButton)
                } else {
                    action(.delete, symbol: "trash", title: strings.delete)
                }
            }
        }
        .padding(10)
        .frame(width: 300, height: 232)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(.white.opacity(0.08)))
        .onHover(perform: hover)
    }

    private func dragProvider() -> NSItemProvider {
        guard let temporary, let type = UTType(filenameExtension: url.pathExtension) else {
            return NSItemProvider(contentsOf: url) ?? NSItemProvider()
        }
        let provider = NSItemProvider()
        provider.suggestedName = url.deletingPathExtension().lastPathComponent
        provider.registerDataRepresentation(forTypeIdentifier: type.identifier, visibility: .all) { completion in
            do { completion(try temporary.imageData(), nil) }
            catch { completion(nil, error) }
            return nil
        }
        return provider
    }

    private var thumbnail: some View {
        Group {
            if let image = model.thumbnail {
                Image(nsImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } else {
                ProgressView().controlSize(.small)
            }
        }
        .frame(width: 280, height: 158)
        .background(Color.black.opacity(0.15), in: RoundedRectangle(cornerRadius: 8))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(alignment: .bottomLeading) {
            if isVideo {
                Image(systemName: "play.circle.fill")
                    .font(.title3)
                    .foregroundStyle(.white, .black.opacity(0.4))
                    .padding(6)
                    .accessibilityHidden(true)
            }
        }
    }

    private func action(_ kind: SystemCaptureAction, symbol: String, title: String) -> some View {
        Button { perform(kind) } label: {
            Group {
                if model.done == kind {
                    Image(systemName: "checkmark").foregroundStyle(.green)
                } else if kind == .copyText, model.working {
                    ProgressView().controlSize(.mini)
                } else {
                    Image(systemName: symbol)
                }
            }
            .font(.system(size: 13, weight: .medium))
            .frame(width: 34, height: 30)
            .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .help(model.done == kind && (kind == .copy || kind == .copyText) ? strings.copied : title)
        .accessibilityLabel(title)
        .disabled(kind == .copyText && model.working)
    }
}


private struct SystemCaptureExpandedView: View {
    @ObservedObject var model: SystemCaptureOverlayModel
    let imageName: String
    let perform: (SystemCaptureAction) -> Void
    @ObservedObject private var l10n = L10n.shared

    var body: some View {
        let strings = SystemCaptureStrings.localized(l10n.language)
        VStack(spacing: 0) {
            ZStack {
                Color(white: 0.11)
                if let image = model.expandedImage {
                    SystemCaptureLiveText(image: image) { model.selectedText = $0 }
                        .padding(20)
                        .accessibilityLabel(imageName)
                } else if let thumbnail = model.thumbnail {
                    Image(nsImage: thumbnail)
                        .resizable()
                        .scaledToFit()
                        .padding(20)
                        .accessibilityLabel(imageName)
                } else if !model.imageLoadFailed {
                    ProgressView()
                        .environment(\.colorScheme, .dark)
                } else {
                    Image(systemName: "photo.badge.exclamationmark")
                        .foregroundStyle(.white)
                        .font(.largeTitle)
                        .accessibilityLabel(imageName)
                }
            }

            Divider()

            // Everything a capture needs sits in one bar under it: copy it,
            // copy its text, close (which throws a temporary capture away)
            // or save it, the one prominent choice.
            HStack(spacing: 10) {
                if model.noText {
                    Text(l10n.s.ocrNoText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Button {
                    perform(.copy)
                } label: {
                    Label(model.done == .copy ? strings.copied : strings.copy,
                          systemImage: model.done == .copy ? "checkmark" : "doc.on.doc")
                }
                .disabled(model.working)
                Button {
                    perform(.copyText)
                } label: {
                    Label(model.done == .copyText ? strings.copied : strings.copyText,
                          systemImage: model.done == .copyText ? "checkmark" : "text.viewfinder")
                }
                .disabled(model.working)
                if model.working {
                    ProgressView().controlSize(.small)
                }
                Spacer(minLength: 12)
                Button(strings.close) { perform(.close) }
                    .keyboardShortcut(.cancelAction)
                Button {
                    perform(.save)
                } label: {
                    Label(FeatureStrings.screenshot(l10n.language).saveButton,
                          systemImage: model.done == .save ? "checkmark" : "square.and.arrow.down")
                }
                .buttonStyle(.borderedProminent)
                .tint(Brand.accent)
                .keyboardShortcut("s", modifiers: .command)
                .disabled(model.working || model.expandedImage == nil)
            }
            .controlSize(.large)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(nsColor: .windowBackgroundColor))
        }
    }
}

private final class SystemCapturePreviewWindow: NSWindow {
    var copySelection: (() -> Bool)?

    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        let modifiers = event.modifierFlags.intersection([.command, .control, .option, .shift])
        if modifiers == .command, event.charactersIgnoringModifiers?.lowercased() == "c",
           copySelection?() == true {
            return true
        }
        return super.performKeyEquivalent(with: event)
    }
}

private struct SystemCaptureLiveText: NSViewRepresentable {
    let image: NSImage
    let selectionChanged: (String) -> Void

    func makeNSView(context: Context) -> SystemCaptureLiveTextView {
        let view = SystemCaptureLiveTextView(frame: .zero)
        view.selectionChanged = selectionChanged
        return view
    }

    func updateNSView(_ view: SystemCaptureLiveTextView, context: Context) {
        view.show(image)
    }

    static func dismantleNSView(_ view: SystemCaptureLiveTextView, coordinator: ()) {
        view.stopAnalysis()
    }
}

private final class SystemCaptureLiveTextView: NSImageView, ImageAnalysisOverlayViewDelegate {
    private let overlay = ImageAnalysisOverlayView(frame: .zero)
    private var analysisTask: Task<Void, Never>?
    var selectionChanged: ((String) -> Void)?

    override init(frame: NSRect) {
        super.init(frame: frame)
        imageScaling = .scaleProportionallyUpOrDown
        overlay.trackingImageView = self
        overlay.preferredInteractionTypes = .textSelection
        overlay.delegate = self
        overlay.translatesAutoresizingMaskIntoConstraints = false
        addSubview(overlay)
        NSLayoutConstraint.activate([
            overlay.leadingAnchor.constraint(equalTo: leadingAnchor),
            overlay.trailingAnchor.constraint(equalTo: trailingAnchor),
            overlay.topAnchor.constraint(equalTo: topAnchor),
            overlay.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
    }

    required init?(coder: NSCoder) { nil }

    override var intrinsicContentSize: NSSize {
        NSSize(width: NSView.noIntrinsicMetric, height: NSView.noIntrinsicMetric)
    }

    func show(_ newImage: NSImage) {
        guard image !== newImage else { return }
        stopAnalysis()
        image = newImage
        overlay.analysis = nil
        guard ImageAnalyzer.isSupported else { return }
        analysisTask = Task { [weak self] in
            let configuration = ImageAnalyzer.Configuration(.text)
            let analysis = try? await ImageAnalyzer().analyze(newImage, orientation: .up,
                                                              configuration: configuration)
            guard !Task.isCancelled, let self else { return }
            self.overlay.analysis = analysis
            self.analysisTask = nil
        }
    }

    func stopAnalysis() {
        analysisTask?.cancel()
        analysisTask = nil
    }

    func textSelectionDidChange(_ overlayView: ImageAnalysisOverlayView) {
        selectionChanged?(overlayView.selectedText)
    }
}
