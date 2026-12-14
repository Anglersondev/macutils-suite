// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint
// Modifications Copyright (C) 2026 Anglerson

import SwiftUI

private struct SettingsSectionFocusModifier: ViewModifier {
    let page: SettingsPage

    @ObservedObject private var router = SettingsRouter.shared
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var latestRequest: UUID?

    func body(content: Content) -> some View {
        ScrollViewReader { proxy in
            content
                .onAppear { consumePendingRequest(using: proxy) }
                .onChange(of: router.requestID) { _, _ in consumePendingRequest(using: proxy) }
        }
    }

    private func consumePendingRequest(using proxy: ScrollViewProxy) {
        guard let request = router.pendingDestinationRequest,
              request.destination.page == page else { return }

        router.consumeDestinationRequest(id: request.id)
        latestRequest = request.id
        // These destinations already put the selected tool at the top.
        guard let anchor = request.destination.sectionAnchor,
              page != .general, page != .energy else { return }

        // Grouped Forms can register their section IDs on the following layout pass.
        DispatchQueue.main.async {
            guard latestRequest == request.id else { return }
            scroll(to: anchor, using: proxy)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                guard latestRequest == request.id else { return }
                scroll(to: anchor, using: proxy)
            }
        }
    }

    private func scroll(to anchor: SettingsSectionAnchor, using proxy: ScrollViewProxy) {
        if reduceMotion {
            proxy.scrollTo(anchor, anchor: .center)
        } else {
            withAnimation(.easeInOut(duration: 0.3)) {
                proxy.scrollTo(anchor, anchor: .center)
            }
        }
    }
}

extension View {
    /// Marks a destination inside a Settings page so search can scroll to it.
    func settingsSectionAnchor(_ anchor: SettingsSectionAnchor) -> some View {
        id(anchor)
    }

    func settingsSectionFocus(for page: SettingsPage) -> some View {
        modifier(SettingsSectionFocusModifier(page: page))
    }
}
