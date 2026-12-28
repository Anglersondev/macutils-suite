// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import SwiftUI
import WebKit

/// The bar along the top of the mini player, which is all that shows folded.
struct MiniPlayerBar: View {
    @ObservedObject var service: MiniPlayerService
    @ObservedObject private var l10n = L10n.shared
    @State private var typed = ""
    @State private var invalid = false
    @FocusState private var editing: Bool
    private var text: NotchMiniPlayerStrings { .localized(l10n.language) }
    private var actions: MouseActionStrings { .localized(l10n.language) }

    var body: some View {
        HStack(spacing: 4) {
            button("xmark", l10n.s.menuClose, action: service.close)
            if service.collapsed { tab } else { controls }
            button(service.collapsed ? "chevron.down" : "chevron.up", service.collapsed ? text.expand : text.collapse) {
                service.setCollapsed(!service.collapsed)
            }
        }
        .padding(.horizontal, 6)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(MiniPlayerSlideArea(service: service))
        .onChange(of: service.address) { _, value in if !editing { typed = value } }
        .onAppear { typed = service.address }
    }

    @ViewBuilder private var tab: some View {
        if service.playback != .none {
            button(service.playback == .playing ? "pause.fill" : "play.fill",
                   service.playback == .playing ? l10n.s.actionPause : l10n.s.actionPlay, action: service.togglePlayback)
        }
        Text(service.pageTitle.isEmpty ? text.title : service.pageTitle)
            .font(.system(size: 11, weight: .medium)).lineLimit(1).truncationMode(.tail)
            .frame(maxWidth: .infinity)
            .allowsHitTesting(false)
    }

    @ViewBuilder private var controls: some View {
        Menu {
            ForEach(MiniPlayerSupport.sites, id: \.bundleID) { site in
                Button(site.name) { if let url = URL(string: site.bundleID) { service.load(url) } }
            }
        } label: {
            Image(systemName: "square.grid.2x2")
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
        .help(actions.openWebsite).accessibilityLabel(actions.openWebsite)
        button("chevron.left", actions.back, action: service.goBack).disabled(!service.canGoBack)
        TextField(text.addressHint, text: $typed)
            .textFieldStyle(.plain).font(.system(size: 11))
            .foregroundStyle(invalid ? .orange : .primary)
            .focused($editing)
            .onSubmit {
                invalid = !service.load(typed: typed)
                if !invalid { editing = false }
            }
            .onChange(of: typed) { _, _ in invalid = false }
            .padding(.horizontal, 8).frame(height: 20)
            .background(.white.opacity(0.1), in: Capsule())
            .help(invalid ? actions.websiteInvalid : text.addressHint)
            .frame(maxWidth: 170)
        // Free room to slide the player by.
        Spacer(minLength: 16)
        button(service.videoOnly ? "doc.richtext" : "play.rectangle", service.videoOnly ? text.wholePage : text.videoOnly,
               action: service.toggleVideoOnly)
        button(service.isLarge ? "arrow.down.right.and.arrow.up.left" : "arrow.up.left.and.arrow.down.right",
               service.isLarge ? text.smaller : text.larger, action: service.toggleSize)
        button("safari", FeatureStrings.commandBar(l10n.language).openInBrowser, action: service.openInBrowser)
    }

    private func button(_ symbol: String, _ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 12, weight: .medium)).frame(width: 24, height: 22)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain).help(title).accessibilityLabel(title)
    }
}

/// The bar's free area: drag it to slide the player along the top, click the
/// folded tab to open it, or double-click the bar to fold it.
private struct MiniPlayerSlideArea: NSViewRepresentable {
    let service: MiniPlayerService
    func makeNSView(context: Context) -> SlideView { SlideView(service: service) }
    func updateNSView(_ view: SlideView, context: Context) {}

    final class SlideView: NSView {
        private let service: MiniPlayerService
        private var start: (mouse: CGPoint, center: CGFloat)?
        private var sliding = false

        init(service: MiniPlayerService) {
            self.service = service
            super.init(frame: .zero)
        }

        required init?(coder: NSCoder) { nil }

        override var mouseDownCanMoveWindow: Bool { false }
        override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

        override func mouseDown(with event: NSEvent) {
            guard let window else { return }
            start = (NSEvent.mouseLocation, window.frame.midX)
            sliding = false
        }

        override func mouseDragged(with event: NSEvent) {
            guard let start else { return }
            let mouse = NSEvent.mouseLocation
            if !sliding, abs(mouse.x - start.mouse.x) < 4, abs(mouse.y - start.mouse.y) < 4 { return }
            sliding = true
            service.slide(center: start.center + mouse.x - start.mouse.x, on: NSScreen.withMouse)
        }

        override func mouseUp(with event: NSEvent) {
            defer { start = nil; sliding = false }
            guard start != nil else { return }
            if sliding { service.save() }
            else if service.collapsed { service.setCollapsed(false) }
            else if event.clickCount == 2 { service.setCollapsed(true) }
        }
    }
}

/// The player's window: the bar, the page and the frame that resizes it.
final class MiniPlayerContentView: NSView {
    private final class BarHost: NSHostingView<MiniPlayerBar> {
        override var mouseDownCanMoveWindow: Bool { false }
        override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    }

    private let service: MiniPlayerService
    private let webView: WKWebView
    private let bar: BarHost
    private let grip = NSView()
    private var start: (mouse: CGPoint, frame: CGRect, edge: MiniPlayerSupport.Edge)?

    /// Keeps the page at its size while the window around it folds.
    var holdsPage = false { didSet { arrange() } }
    var showsGrip = true {
        didSet {
            grip.isHidden = !showsGrip
            window?.invalidateCursorRects(for: self)
        }
    }

    init(service: MiniPlayerService, webView: WKWebView) {
        self.service = service
        self.webView = webView
        bar = BarHost(rootView: MiniPlayerBar(service: service))
        super.init(frame: CGRect(origin: .zero, size: MiniPlayerSupport.small))
        wantsLayer = true
        layer?.backgroundColor = NSColor(white: 0.09, alpha: 1).cgColor
        // Square at the top, where it hangs from the menu bar.
        layer?.cornerRadius = 12
        layer?.cornerCurve = .continuous
        layer?.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        layer?.masksToBounds = true
        bar.sizingOptions = []
        grip.wantsLayer = true
        grip.layer?.backgroundColor = NSColor(white: 1, alpha: 0.35).cgColor
        grip.layer?.cornerRadius = 2
        [webView, grip, bar].forEach(addSubview)
        arrange()
    }

    required init?(coder: NSCoder) { nil }

    override var mouseDownCanMoveWindow: Bool { false }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        arrange()
    }

    override func resizeSubviews(withOldSize oldSize: NSSize) { arrange() }

    private func arrange() {
        let barHeight = MiniPlayerSupport.barHeight, side = MiniPlayerSupport.sideMargin, bottom = MiniPlayerSupport.bottomMargin
        bar.frame = CGRect(x: 0, y: bounds.height - barHeight, width: bounds.width, height: barHeight)
        grip.frame = CGRect(x: bounds.midX - 22, y: (bottom - 4) / 2, width: 44, height: 4)
        // A page showing its own full-screen window is not here to place.
        guard webView.superview === self else { return }
        if holdsPage {
            let size = webView.frame.size
            webView.setFrameOrigin(CGPoint(x: (bounds.width - size.width) / 2, y: bounds.height - barHeight - size.height))
        } else {
            webView.frame = CGRect(x: side, y: bottom, width: max(0, bounds.width - side * 2),
                                   height: max(0, bounds.height - barHeight - bottom))
        }
    }

    override func resetCursorRects() {
        guard showsGrip else { return }
        let side = MiniPlayerSupport.sideMargin, bottom = MiniPlayerSupport.bottomMargin
        let height = max(0, bounds.height - MiniPlayerSupport.barHeight - bottom)
        addCursorRect(CGRect(x: 0, y: bottom, width: side, height: height), cursor: .resizeLeftRight)
        addCursorRect(CGRect(x: bounds.width - side, y: bottom, width: side, height: height), cursor: .resizeLeftRight)
        addCursorRect(CGRect(x: 0, y: 0, width: bounds.width, height: bottom), cursor: .resizeUpDown)
    }

    override func mouseDown(with event: NSEvent) {
        guard !service.collapsed, let window,
              let edge = MiniPlayerSupport.edge(at: convert(event.locationInWindow, from: nil), in: bounds.size) else { return }
        start = (NSEvent.mouseLocation, window.frame, edge)
    }

    override func mouseDragged(with event: NSEvent) {
        guard let start else { return }
        let mouse = NSEvent.mouseLocation
        service.resize(from: start.frame, edge: start.edge,
                       by: CGSize(width: mouse.x - start.mouse.x, height: mouse.y - start.mouse.y))
    }

    override func mouseUp(with event: NSEvent) {
        if start != nil { service.save() }
        start = nil
    }
}

/// What the island opens with nothing playing, chosen where it is shown.
struct NotchPlayerMenu: View {
    let title: String
    var size: CGFloat = 13
    var maxWidth: CGFloat = 200
    @ObservedObject private var l10n = L10n.shared
    @AppStorage(DefaultsKey.notchPreferredPlayer) private var player = NotchPreferredPlayer.automatic
    @State private var installed: [NotchPreferredPlayer.Choice] = []

    var body: some View {
        let actions = MouseActionStrings.localized(l10n.language)
        let music = FeatureStrings.notchMusicExtras(l10n.language)
        Menu {
            row(NotchPreferredPlayer.automatic, music.automaticSource)
            ForEach(NotchPreferredPlayer.choices(in: installed, including: player), id: \.bundleID) { row($0.bundleID, $0.name) }
            Divider()
            ForEach(NotchPreferredPlayer.sites, id: \.bundleID) { row($0.bundleID, $0.name) }
            Divider()
            Button(actions.openApp) {
                NotchService.shared.perform {
                    MouseButtonAppChooser.choose(prompt: actions.chooseAppPrompt) { path in
                        if let app = NotchPreferredPlayer.appChoice(path: path) { player = app }
                    }
                }
            }
            Button(actions.openWebsite) { NotchService.shared.perform { NotchPlayerSitePrompt.show() } }
            if MiniPlayerSupport.isOn() {
                Divider()
                Button(NotchMiniPlayerStrings.localized(l10n.language).title) {
                    NotchService.shared.perform { MiniPlayerService.shared.show() }
                }
            }
        } label: {
            Text(title).lineLimit(1).truncationMode(.tail)
        }
        .menuStyle(.borderlessButton)
        .frame(maxWidth: maxWidth)
        .fixedSize()
        .font(.system(size: size))
        .foregroundStyle(.secondary)
        .help(music.preferredPlayer)
        .accessibilityLabel(music.preferredPlayer)
        .accessibilityValue(title)
        .task { installed = await NotchPreferredPlayer.loadInstalled() ?? installed }
    }

    private func row(_ id: String, _ name: String) -> some View {
        Button { player = id } label: {
            if player == id { Label(name, systemImage: "checkmark") } else { Text(name) }
        }
    }
}

/// Asks for a site's address from the island, where no page is open to type in.
enum NotchPlayerSitePrompt {
    static func show(typed: String? = nil, invalid: Bool = false) {
        let language = L10n.shared.language
        let actions = MouseActionStrings.localized(language)
        let alert = NSAlert()
        alert.messageText = FeatureStrings.notchMusicExtras(language).preferredPlayer
        alert.informativeText = invalid ? actions.websiteInvalid : actions.websiteLabel
        alert.addButton(withTitle: actions.save)
        alert.addButton(withTitle: actions.cancel)
        let field = NSTextField(frame: CGRect(x: 0, y: 0, width: 300, height: 24))
        field.placeholderString = NotchMiniPlayerStrings.localized(language).addressHint
        field.stringValue = typed ?? NotchPreferredPlayer.site(for: NotchPreferredPlayer.choice())?.absoluteString ?? ""
        alert.accessoryView = field
        alert.window.initialFirstResponder = field
        NonModalAlert.present(alert) { response in
            guard response == .alertFirstButtonReturn else { return }
            guard let site = NotchPreferredPlayer.siteChoice(typed: field.stringValue) else {
                return show(typed: field.stringValue, invalid: true)
            }
            UserDefaults.standard.set(site, forKey: DefaultsKey.notchPreferredPlayer)
        }
    }
}
