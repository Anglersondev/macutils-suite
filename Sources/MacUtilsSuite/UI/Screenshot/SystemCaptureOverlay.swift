// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import AVFoundation
import QuickLookThumbnailing
import SwiftUI
import UniformTypeIdentifiers
import Vision

/// The panel shown after a macOS screenshot or recording: a thumbnail that
/// drags as the file, and the actions people reach for next. It never takes
/// the keyboard unless clicked, and closes on its own unless the pointer is
/// over it.
final class SystemCaptureOverlayController {
    private let url: URL
    private let isVideo: Bool
    private let onClose: (SystemCaptureOverlayController) -> Void
    private let model = SystemCaptureOverlayModel()
    private var panel: SystemCaptureOverlayPanel?
    private var dismissWork: DispatchWorkItem?
    private var pointerInside = false
    private var closed = false

    private static let size = CGSize(width: 300, height: 232)

    init(url: URL, onClose: @escaping (SystemCaptureOverlayController) -> Void) {
        self.url = url
        self.isVideo = UTType(filenameExtension: url.pathExtension)?.conforms(to: .movie) == true
        self.onClose = onClose
    }

    func show() {
        let view = SystemCaptureOverlayView(url: url, isVideo: isVideo, model: model,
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
        guard seconds > 0, !pointerInside else { return }
        let work = DispatchWorkItem { [weak self] in self?.close() }
        dismissWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(seconds), execute: work)
    }

    // MARK: Actions

    private func perform(_ action: SystemCaptureAction) {
        switch action {
        case .copy:
            copyToPasteboard()
            model.flash(.copy)
        case .copyText:
            copyText()
        case .edit:
            edit()
            close()
        case .pin:
            pin()
            close()
        case .airDrop:
            NSSharingService(named: .sendViaAirDrop)?.perform(withItems: [url])
        case .showInFinder:
            NSWorkspace.shared.activateFileViewerSelecting([url])
            close()
        case .delete:
            NSWorkspace.shared.recycle([url]) { _, _ in }
            close()
        case .close:
            close()
        }
    }

    /// One pasteboard item: the picture itself for apps that paste images,
    /// and the file for Finder and mail.
    private func copyToPasteboard() {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        let item = NSPasteboardItem()
        if !isVideo, let data = try? Data(contentsOf: url) {
            let type = UTType(filenameExtension: url.pathExtension)
            item.setData(data, forType: type == .png ? .png : NSPasteboard.PasteboardType(type?.identifier ?? "public.data"))
            if type != .png, let tiff = NSImage(data: data)?.tiffRepresentation {
                item.setData(tiff, forType: .tiff)
            }
        }
        item.setString(url.absoluteString, forType: .fileURL)
        pasteboard.writeObjects([item])
    }

    private func copyText() {
        let url = self.url
        model.working = true
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let text = Self.recognizeText(at: url)
            DispatchQueue.main.async {
                guard let self else { return }
                self.model.working = false
                if let text, !text.isEmpty {
                    let pasteboard = NSPasteboard.general
                    pasteboard.clearContents()
                    pasteboard.setString(text, forType: .string)
                    self.model.flash(.copyText)
                } else {
                    QuickToolHUD.show(icon: "text.viewfinder", message: L10n.shared.s.ocrNoText)
                }
            }
        }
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
        } else if AppFeature.screenshot.isAvailable {
            ScreenshotService.shared.editImage(at: url)
        } else {
            Self.open(url, with: "com.apple.Preview")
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
    case copy, copyText, edit, pin, airDrop, showInFinder, delete, close
}

final class SystemCaptureOverlayModel: ObservableObject {
    @Published var thumbnail: NSImage?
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
    @ObservedObject var model: SystemCaptureOverlayModel
    let perform: (SystemCaptureAction) -> Void
    let hover: (Bool) -> Void
    @ObservedObject private var l10n = L10n.shared

    private var strings: SystemCaptureStrings { SystemCaptureStrings.localized(l10n.language) }

    var body: some View {
        VStack(spacing: 10) {
            ZStack(alignment: .topTrailing) {
                thumbnail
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
                action(.edit, symbol: isVideo ? "scissors" : "pencil.tip.crop.circle",
                       title: isVideo ? strings.editVideo : strings.edit)
                if !isVideo {
                    action(.pin, symbol: "pin", title: strings.pin)
                }
                action(.airDrop, symbol: "dot.radiowaves.left.and.right", title: strings.airDrop)
                action(.showInFinder, symbol: "folder", title: strings.showInFinder)
                action(.delete, symbol: "trash", title: strings.delete)
            }
        }
        .padding(10)
        .frame(width: 300, height: 232)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(.white.opacity(0.08)))
        .onHover(perform: hover)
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
        .onDrag { NSItemProvider(contentsOf: url) ?? NSItemProvider() }
        .help(strings.dragHint)
        .accessibilityLabel(url.lastPathComponent)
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
        .help(model.done == kind ? strings.copied : title)
        .accessibilityLabel(title)
        .disabled(kind == .copyText && model.working)
    }
}
