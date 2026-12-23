// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import Carbon.HIToolbox
import SwiftUI
#if canImport(Translation)
import Translation
#endif

/// Translate from screen: the person drags over some text, the text is read
/// on the Mac with the same recognition Screen OCR uses, and macOS's own
/// translation turns it into the chosen language. Nothing leaves the Mac.
/// A small card shows both and offers to copy either; it is the only thing
/// kept alive, and only while it is on screen.
final class ScreenTranslateService: ObservableObject {
    static let shared = ScreenTranslateService()
    private(set) static var isLoaded = false

    @Published private(set) var shortcutRegistrationFailed = false

    private let hotkey = QuickToolHotkey(id: 92)
    private var panel: TranslatePanel?
    private var keyMonitor: Any?
    private var resignObserver: NSObjectProtocol?
    private var generation = 0

    private init() {
        Self.isLoaded = true
        hotkey.onPress = { [weak self] in self?.start() }
    }

    static func syncWithPreferences() {
        guard AppFeature.screenTranslate.isAvailable || isLoaded else { return }
        shared.sync()
    }

    private func sync() {
        let available = AppFeature.screenTranslate.isAvailable
        let role = GlobalShortcutRole.screenTranslate
        let enabled = available
            && UserDefaults.standard.bool(forKey: DefaultsKey.screenTranslateShortcutEnabled)
        shortcutRegistrationFailed = !hotkey.sync(enabled: enabled, shortcut: role.savedShortcut,
                                                  storageKey: role.storageKey)
        if !available {
            generation += 1
            closeCard()
        }
    }

    /// Picks an area, then reads and translates it.
    func start() {
        guard AppFeature.screenTranslate.isAvailable else { return }
        guard Permissions.shared.screenRecording else {
            Permissions.shared.requestScreenRecording()
            return
        }
        closeCard()
        let strings = ScreenTranslateStrings.localized(L10n.shared.language)
        ScreenRegionPicker.pick(hint: strings.selectHint) { [weak self] selection in
            guard let self, let selection else { return }
            self.read(selection)
        }
    }

    private func read(_ selection: ScreenRegionPicker.Selection) {
        generation += 1
        let generation = generation
        let languages = MediaSupport.recognitionLanguages(for: L10n.shared.language.rawValue)
        // The picker's dim has to leave the screen before the photograph.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            Task {
                let image = await ScreenshotCaptureEngine.captureDisplayRegion(
                    displayID: selection.screen.displayID,
                    pixelRect: selection.displayPixelRect,
                    includePointer: false,
                    hideMacUtilsSuiteWindows: true,
                    protectedWindowIDs: [])
                guard let image else {
                    await MainActor.run { self.fail(generation: generation) }
                    return
                }
                DispatchQueue.global(qos: .userInitiated).async {
                    let outcome = ScreenTextService.outcome(for: image,
                                                            detectQRCodes: false,
                                                            removeLineBreaks: true,
                                                            fallbackLanguages: languages)
                    DispatchQueue.main.async { [weak self] in
                        guard let self, self.generation == generation,
                              AppFeature.screenTranslate.isAvailable else { return }
                        if case .text(let text) = outcome {
                            self.present(text: text, near: selection)
                        } else {
                            QuickToolHUD.show(icon: "character.bubble",
                                              message: ScreenTranslateStrings.localized(L10n.shared.language).noText)
                        }
                    }
                }
            }
        }
    }

    private func fail(generation: Int) {
        guard self.generation == generation else { return }
        QuickToolHUD.show(icon: "exclamationmark.triangle",
                          message: FloatingWindowStrings.localized(L10n.shared.language).failed)
    }

    private func present(text: String, near selection: ScreenRegionPicker.Selection) {
        closeCard()
        let saved = UserDefaults.standard.string(forKey: DefaultsKey.screenTranslateTarget)
        let model = ScreenTranslateModel(
            original: text,
            target: ScreenTranslateSupport.resolvedTarget(saved: saved,
                                                          appLanguage: L10n.shared.language.rawValue))
        model.onClose = { [weak self] in self?.closeCard() }
        if #unavailable(macOS 15.0) {
            // No on-device translation before macOS 15: keep the text useful.
            let pasteboard = NSPasteboard.general
            pasteboard.clearContents()
            pasteboard.setString(text, forType: .string)
            model.result = .unsupported
        }

        let size = CGSize(width: 440, height: 300)
        let panel = TranslatePanel(contentRect: CGRect(origin: .zero, size: size),
                                   styleMask: [.borderless, .nonactivatingPanel],
                                   backing: .buffered, defer: false)
        panel.level = .floating
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.isReleasedWhenClosed = false
        panel.isMovableByWindowBackground = true
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        let host = NSHostingView(rootView: ScreenTranslateCard(model: model))
        host.frame = CGRect(origin: .zero, size: size)
        host.autoresizingMask = [.width, .height]
        panel.contentView = host
        panel.setFrame(Self.frame(for: size, near: selection), display: false)
        self.panel = panel
        panel.makeKeyAndOrderFront(nil)

        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self, event.window === self.panel, event.keyCode == UInt16(kVK_Escape) else { return event }
            self.closeCard()
            return nil
        }
        // A click anywhere else puts the card away, like a popover.
        resignObserver = NotificationCenter.default.addObserver(
            forName: NSWindow.didResignKeyNotification, object: panel, queue: .main
        ) { [weak self] _ in
            // The system's own language download asks in a sheet on the card;
            // that is not a click elsewhere.
            DispatchQueue.main.async {
                guard let self, let panel = self.panel, NSApp.keyWindow !== panel,
                      panel.attachedSheet == nil, NSApp.keyWindow?.sheetParent !== panel else { return }
                self.closeCard()
            }
        }
    }

    /// Below the selection when there is room, above it otherwise, always on
    /// the same display.
    private static func frame(for size: CGSize, near selection: ScreenRegionPicker.Selection) -> CGRect {
        let visible = selection.screen.visibleFrame
        var origin = CGPoint(x: selection.rect.midX - size.width / 2, y: selection.rect.minY - size.height - 12)
        if origin.y < visible.minY { origin.y = selection.rect.maxY + 12 }
        if origin.y + size.height > visible.maxY { origin.y = visible.maxY - size.height - 12 }
        origin.x = min(max(origin.x, visible.minX + 12), visible.maxX - size.width - 12)
        origin.y = max(origin.y, visible.minY + 12)
        return CGRect(origin: origin, size: size)
    }

    func closeCard() {
        if let keyMonitor { NSEvent.removeMonitor(keyMonitor) }
        keyMonitor = nil
        if let resignObserver { NotificationCenter.default.removeObserver(resignObserver) }
        resignObserver = nil
        guard let panel else { return }
        self.panel = nil
        panel.orderOut(nil)
        panel.contentView = nil
    }
}

private final class TranslatePanel: OverlayPanel {
    override var canBecomeKey: Bool { true }
}

final class ScreenTranslateModel: ObservableObject {
    enum Result: Equatable {
        case translating
        case done(String)
        case failed
        case unsupported
    }

    let original: String
    @Published var target: String
    @Published var result: Result = .translating
    var onClose: (() -> Void)?

    init(original: String, target: String) {
        self.original = original
        self.target = target
    }

    func choose(_ identifier: String) {
        guard identifier != target else { return }
        UserDefaults.standard.set(identifier, forKey: DefaultsKey.screenTranslateTarget)
        target = identifier
        if result != .unsupported { result = .translating }
    }

    /// A result for a language that is no longer the chosen one is dropped.
    func finish(_ result: Result, for target: String) {
        guard target == self.target else { return }
        self.result = result
    }

    var translatedText: String? {
        if case .done(let text) = result { return text }
        return nil
    }
}

private struct ScreenTranslateCard: View {
    @ObservedObject var model: ScreenTranslateModel
    @ObservedObject private var l10n = L10n.shared

    var body: some View {
        let strings = ScreenTranslateStrings.localized(l10n.language)
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "character.bubble")
                    .foregroundStyle(Brand.accent)
                Text(strings.title)
                    .font(.headline)
                Spacer()
                Picker(strings.targetLanguage, selection: Binding(get: { model.target },
                                                                  set: { model.choose($0) })) {
                    ForEach(ScreenTranslateSupport.targetIdentifiers, id: \.self) { identifier in
                        Text(languageName(identifier)).tag(identifier)
                    }
                }
                .labelsHidden()
                .fixedSize()
                .disabled(model.result == .unsupported)
                Button {
                    model.onClose?()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .help(strings.close)
            }

            ScrollView {
                Text(model.original)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxHeight: 70)

            Divider()

            ScrollView {
                Group {
                    switch model.result {
                    case .translating:
                        HStack(spacing: 8) {
                            ProgressView().controlSize(.small)
                            Text(strings.translating).foregroundStyle(.secondary)
                        }
                    case .done(let text):
                        Text(text)
                            .font(.body)
                            .textSelection(.enabled)
                    case .failed:
                        Text(strings.failed)
                            .font(.callout)
                            .foregroundStyle(.orange)
                    case .unsupported:
                        Text(strings.needsNewerMacOS)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxHeight: .infinity)

            HStack {
                Button(strings.copyOriginal) { copy(model.original) }
                Spacer()
                Button(strings.copyTranslation) {
                    if let text = model.translatedText { copy(text) }
                }
                .keyboardShortcut(.defaultAction)
                .disabled(model.translatedText == nil)
            }
            .controlSize(.regular)
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08))
        }
        .tint(Brand.accent)
        .background(translationRunner)
    }

    @ViewBuilder
    private var translationRunner: some View {
        #if canImport(Translation)
        if #available(macOS 15.0, *) {
            if model.result != .unsupported {
                TranslationRunner(model: model)
            }
        }
        #endif
    }

    private func languageName(_ identifier: String) -> String {
        let locale = Locale(identifier: l10n.language.rawValue)
        return locale.localizedString(forIdentifier: identifier)?.localizedCapitalized ?? identifier
    }

    private func copy(_ text: String) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
        model.onClose?()
        QuickToolHUD.showCopied(title: ScreenTranslateStrings.localized(l10n.language).title, detail: text)
    }
}

#if canImport(Translation)
/// Holds the system translation session for the card. A new target makes a
/// new configuration, which runs the task again.
@available(macOS 15.0, *)
private struct TranslationRunner: View {
    @ObservedObject var model: ScreenTranslateModel
    @State private var configuration: TranslationSession.Configuration?

    var body: some View {
        Color.clear
            .frame(width: 0, height: 0)
            .translationTask(configuration) { session in
                let (text, target) = await MainActor.run { (model.original, model.target) }
                let result: ScreenTranslateModel.Result
                do {
                    result = .done(try await session.translate(text).targetText)
                } catch {
                    result = .failed
                }
                // Choosing another language cancels this run, and the
                // cancellation arrives as an error. Only the run for the
                // language on the card may answer.
                await MainActor.run { model.finish(result, for: target) }
            }
            .onAppear {
                configuration = TranslationSession.Configuration(
                    source: nil, target: Locale.Language(identifier: model.target))
            }
            .onChange(of: model.target) { _, target in
                configuration = TranslationSession.Configuration(
                    source: nil, target: Locale.Language(identifier: target))
            }
    }
}
#endif
