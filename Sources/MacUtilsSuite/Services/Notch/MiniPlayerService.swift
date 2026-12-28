// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import SwiftUI
import WebKit

/// A small web player fixed to the top of the screen, over other windows. It
/// slides along the top, takes any size and folds into a tab while it plays.
/// Nothing loads until it is opened, and closing it ends the page and its sound.
final class MiniPlayerService: NSObject, ObservableObject, NSWindowDelegate, WKNavigationDelegate, WKUIDelegate,
                               WKScriptMessageHandler {
    static let shared = MiniPlayerService()

    @Published private(set) var address = ""
    @Published private(set) var canGoBack = false
    @Published private(set) var videoOnly = false
    @Published private(set) var isLarge = false
    @Published private(set) var collapsed = false
    @Published private(set) var pageTitle = ""
    @Published private(set) var playback = MiniPlayerSupport.Playback.none
    private(set) var webView: WKWebView?
    private(set) var panel: NSPanel?
    private var content: MiniPlayerContentView?
    private var observations: [NSKeyValueObservation] = []
    private var screenObserver: NSObjectProtocol?
    /// The unfolded size and the place along the top, kept for the next time.
    private var size = MiniPlayerSupport.small
    private var position = 0.5

    var isOpen: Bool { panel != nil }

    /// Opens `site`, or brings the window back as it was left.
    func show(_ site: URL? = nil) {
        if panel == nil {
            makePanel()
            load(site ?? MiniPlayerSupport.startPage())
        } else {
            if let site { load(site) }
            setCollapsed(false)
        }
        panel?.orderFrontRegardless()
        panel?.makeKey()
        // The page takes the keyboard, not the address, which would keep the
        // text it had when it took it.
        panel?.makeFirstResponder(webView)
    }

    func toggle() { isOpen ? close() : show() }

    func close() { panel?.close() }

    func load(_ url: URL) {
        guard MiniPlayerSupport.allows(url) else { return }
        videoOnly = false
        webView?.load(URLRequest(url: url))
    }

    /// False when the text is not a web address.
    @discardableResult
    func load(typed: String) -> Bool {
        guard let address = MouseButtonAction.webAddress(typed), let url = URL(string: address) else { return false }
        load(url)
        return true
    }

    func goBack() { webView?.goBack() }

    func openInBrowser() {
        guard let url = webView?.url, ["http", "https"].contains(url.scheme?.lowercased()) else { return }
        NSWorkspace.shared.open(url)
        close()
    }

    func toggleVideoOnly() {
        let on = !videoOnly
        webView?.evaluateJavaScript(MiniPlayerSupport.videoOnlyScript(on)) { [weak self] result, _ in
            self?.videoOnly = on && (result as? Bool == true)
        }
    }

    func toggleSize() {
        size = MiniPlayerSupport.otherSize(than: size)
        place(animated: true)
        save()
    }

    func togglePlayback() { webView?.evaluateJavaScript(MiniPlayerSupport.playPauseScript, completionHandler: nil) }

    /// Folds the player into its tab, still playing, or opens it again.
    func setCollapsed(_ value: Bool) {
        guard let panel, collapsed != value else { return }
        // The page keeps its size while folded, so it has nothing to lay out.
        content?.holdsPage = true
        collapsed = value
        content?.showsGrip = !value
        panel.makeFirstResponder(value ? nil : webView)
        place(animated: true) { [weak self] in
            guard let self, !self.collapsed else { return }
            self.content?.holdsPage = false
        }
    }

    // MARK: - Place and size

    /// Slides the player along the top, or to the top of another display.
    func slide(center: CGFloat, on screen: NSScreen?) {
        guard let panel, let screen = screen ?? panel.screen else { return }
        let area = Self.area(of: screen)
        let wanted = CGRect(x: center, y: 0, width: 0, height: 0)
        let frame = MiniPlayerSupport.docked(currentSize, at: MiniPlayerSupport.position(of: wanted, in: area), in: area)
        position = MiniPlayerSupport.position(of: frame, in: area)
        panel.setFrame(frame, display: true)
    }

    func resize(from start: CGRect, edge: MiniPlayerSupport.Edge, by offset: CGSize) {
        guard let panel, !collapsed, let screen = panel.screen ?? NSScreen.main else { return }
        let area = Self.area(of: screen)
        let frame = MiniPlayerSupport.resized(start, edge: edge, by: offset, in: area)
        size = frame.size
        position = MiniPlayerSupport.position(of: frame, in: area)
        panel.setFrame(frame, display: true)
        updateIsLarge()
    }

    func save() {
        UserDefaults.standard.set(Double(size.width), forKey: DefaultsKey.notchMiniPlayerWidth)
        UserDefaults.standard.set(Double(size.height), forKey: DefaultsKey.notchMiniPlayerHeight)
        UserDefaults.standard.set(position, forKey: DefaultsKey.notchMiniPlayerPosition)
    }

    private func restore() {
        let defaults = UserDefaults.standard
        let width = defaults.double(forKey: DefaultsKey.notchMiniPlayerWidth)
        let height = defaults.double(forKey: DefaultsKey.notchMiniPlayerHeight)
        size = CGSize(width: max(width.isFinite ? width : 0, MiniPlayerSupport.minimum.width),
                      height: max(height.isFinite ? height : 0, MiniPlayerSupport.minimum.height))
        position = defaults.double(forKey: DefaultsKey.notchMiniPlayerPosition)
    }

    private var currentSize: CGSize { collapsed ? MiniPlayerSupport.tab : size }

    private static func area(of screen: NSScreen) -> CGRect {
        MiniPlayerSupport.area(screen: screen.frame, visible: screen.visibleFrame,
                               safeTop: screen.safeAreaInsets.top, barThickness: NSStatusBar.system.thickness)
    }

    private func place(on screen: NSScreen? = nil, animated: Bool = false, completion: (() -> Void)? = nil) {
        updateIsLarge()
        guard let panel, let screen = screen ?? panel.screen ?? NSScreen.main else { completion?(); return }
        let frame = MiniPlayerSupport.docked(currentSize, at: position, in: Self.area(of: screen))
        guard animated, !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion else {
            panel.setFrame(frame, display: true)
            completion?()
            return
        }
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.22
            context.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            panel.animator().setFrame(frame, display: true)
        }, completionHandler: completion)
    }

    private func updateIsLarge() {
        let large = MiniPlayerSupport.isLarge(size)
        if isLarge != large { isLarge = large }
    }

    private func makePanel() {
        let configuration = WKWebViewConfiguration()
        // The version Safari reports, so sites serve the page they give it.
        configuration.applicationNameForUserAgent = "Version/18.6 Safari/605.1.15"
        configuration.userContentController.addUserScript(WKUserScript(
            source: MiniPlayerSupport.playbackObserverScript, injectionTime: .atDocumentStart,
            forMainFrameOnly: true, in: .defaultClient))
        configuration.userContentController.add(self, contentWorld: .defaultClient, name: MiniPlayerSupport.playbackMessage)
        let web = WKWebView(frame: .zero, configuration: configuration)
        web.navigationDelegate = self
        web.uiDelegate = self
        web.allowsBackForwardNavigationGestures = true
        observations = [
            web.observe(\.url) { [weak self] web, _ in self?.address = web.url?.host ?? "" },
            web.observe(\.canGoBack) { [weak self] web, _ in self?.canGoBack = web.canGoBack },
            web.observe(\.title) { [weak self] web, _ in self?.pageTitle = web.title ?? "" },
        ]
        webView = web

        let panel = MiniPlayerPanel(contentRect: CGRect(origin: .zero, size: MiniPlayerSupport.small),
                                    styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        panel.title = NotchMiniPlayerStrings.localized(L10n.shared.language).title
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.isMovable = false
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.appearance = NSAppearance(named: .darkAqua)
        panel.delegate = self
        let content = MiniPlayerContentView(service: self, webView: web)
        panel.contentView = content
        self.content = content
        self.panel = panel
        restore()
        place(on: NSScreen.withMouse ?? NSScreen.main)
        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main
        ) { [weak self] _ in self?.place() }
    }

    func windowWillClose(_ notification: Notification) {
        observations.removeAll()
        if let screenObserver { NotificationCenter.default.removeObserver(screenObserver) }
        screenObserver = nil
        webView?.configuration.userContentController.removeAllScriptMessageHandlers()
        webView?.stopLoading()
        webView?.navigationDelegate = nil
        webView?.uiDelegate = nil
        webView?.closeAllMediaPresentations {}
        webView?.loadHTMLString("", baseURL: nil)
        webView = nil
        panel?.delegate = nil
        panel?.contentView = nil
        panel = nil
        content = nil
        address = ""
        canGoBack = false
        videoOnly = false
        collapsed = false
        pageTitle = ""
        playback = .none
    }

    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let state = (message.body as? String).flatMap(MiniPlayerSupport.Playback.init), playback != state else { return }
        playback = state
    }

    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        decisionHandler(MiniPlayerSupport.allows(action.request.url) && !action.shouldPerformDownload ? .allow : .cancel)
    }

    func webView(_ webView: WKWebView, decidePolicyFor response: WKNavigationResponse,
                 decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
        decisionHandler(response.canShowMIMEType ? .allow : .cancel)
    }

    func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
        videoOnly = false
        playback = .none
    }

    /// A page that ended unexpectedly loads again instead of staying blank.
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) { webView.reload() }

    /// One window only: a link meant for a new one opens here.
    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                 for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if MiniPlayerSupport.allows(action.request.url) { webView.load(action.request) }
        return nil
    }

    func webView(_ webView: WKWebView, requestMediaCapturePermissionFor origin: WKSecurityOrigin,
                 initiatedByFrame frame: WKFrameInfo, type: WKMediaCaptureType,
                 decisionHandler: @escaping (WKPermissionDecision) -> Void) {
        decisionHandler(.deny)
    }
}

/// Takes the keyboard for the address and the page, and leaves it with the
/// app in use while only the tab shows.
private final class MiniPlayerPanel: OverlayPanel {
    override var canBecomeKey: Bool { !MiniPlayerService.shared.collapsed }
}
