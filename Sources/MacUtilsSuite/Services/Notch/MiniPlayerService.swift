// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import AppKit
import SwiftUI
import WebKit

/// A small web player that floats over other windows. Nothing loads until it
/// is opened, and closing it ends the page and its sound.
final class MiniPlayerService: NSObject, ObservableObject, NSWindowDelegate, WKNavigationDelegate, WKUIDelegate {
    static let shared = MiniPlayerService()

    @Published private(set) var address = ""
    @Published private(set) var canGoBack = false
    @Published private(set) var videoOnly = false
    @Published private(set) var isLarge = false
    private(set) var webView: WKWebView?
    private(set) var panel: NSPanel?
    private var observations: [NSKeyValueObservation] = []

    var isOpen: Bool { panel != nil }

    /// Opens `site`, or brings the window back as it was left.
    func show(_ site: URL? = nil) {
        if panel == nil {
            makePanel()
            load(site ?? MiniPlayerSupport.startPage())
        } else if let site { load(site) }
        panel?.orderFrontRegardless()
        panel?.makeKey()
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
        guard let panel, let visible = (panel.screen ?? NSScreen.main)?.visibleFrame else { return }
        panel.setFrame(MiniPlayerSupport.resized(panel.frame, in: visible), display: true,
                       animate: !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion)
    }

    private func makePanel() {
        let configuration = WKWebViewConfiguration()
        // The version Safari reports, so sites serve the page they give it.
        configuration.applicationNameForUserAgent = "Version/18.6 Safari/605.1.15"
        let web = WKWebView(frame: .zero, configuration: configuration)
        web.navigationDelegate = self
        web.uiDelegate = self
        web.allowsBackForwardNavigationGestures = true
        observations = [
            web.observe(\.url) { [weak self] web, _ in self?.address = web.url?.host ?? "" },
            web.observe(\.canGoBack) { [weak self] web, _ in self?.canGoBack = web.canGoBack },
        ]
        webView = web

        let panel = OverlayPanel(contentRect: CGRect(origin: .zero, size: MiniPlayerSupport.small),
                                 styleMask: [.titled, .closable, .resizable, .fullSizeContentView, .nonactivatingPanel],
                                 backing: .buffered, defer: false)
        panel.title = NotchMiniPlayerStrings.localized(L10n.shared.language).title
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.standardWindowButton(.miniaturizeButton)?.isHidden = true
        panel.standardWindowButton(.zoomButton)?.isHidden = true
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.minSize = MiniPlayerSupport.minimum
        panel.appearance = NSAppearance(named: .darkAqua)
        panel.delegate = self
        panel.contentView = NSHostingView(rootView: MiniPlayerView(service: self, webView: web))
        if let visible = NSScreen.main?.visibleFrame {
            panel.setFrameOrigin(CGPoint(x: visible.maxX - panel.frame.width - 16, y: visible.minY + 16))
        }
        self.panel = panel
        isLarge = MiniPlayerSupport.isLarge(panel.frame.size)
    }

    func windowDidResize(_ notification: Notification) {
        guard let panel else { return }
        let large = MiniPlayerSupport.isLarge(panel.frame.size)
        if isLarge != large { isLarge = large }
    }

    func windowWillClose(_ notification: Notification) {
        observations.removeAll()
        webView?.stopLoading()
        webView?.navigationDelegate = nil
        webView?.uiDelegate = nil
        webView?.closeAllMediaPresentations {}
        webView?.loadHTMLString("", baseURL: nil)
        webView = nil
        panel?.delegate = nil
        panel?.contentView = nil
        panel = nil
        address = ""
        canGoBack = false
        videoOnly = false
    }

    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        decisionHandler(MiniPlayerSupport.allows(action.request.url) && !action.shouldPerformDownload ? .allow : .cancel)
    }

    func webView(_ webView: WKWebView, decidePolicyFor response: WKNavigationResponse,
                 decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
        decisionHandler(response.canShowMIMEType ? .allow : .cancel)
    }

    func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) { videoOnly = false }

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
