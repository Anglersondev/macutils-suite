// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

enum MiniPlayerSupport {
    static let sites: [NotchPreferredPlayer.Choice] = [
        ("https://www.youtube.com/", "YouTube"),
        ("https://music.youtube.com/", "YouTube Music"),
        ("https://www.instagram.com/", "Instagram"),
        ("https://www.tiktok.com/", "TikTok"),
    ]
    static let barHeight: CGFloat = 32
    /// The frame around the page, where the window is dragged to another size.
    static let sideMargin: CGFloat = 5
    static let bottomMargin: CGFloat = 12
    // Both sizes give a widescreen video the whole page area.
    static let small = CGSize(width: 442, height: 287)
    static let large = CGSize(width: 858, height: 521)
    static let minimum = CGSize(width: 320, height: 200)
    /// Folded, only a tab with the bar stays at the top of the screen.
    static let tab = CGSize(width: 280, height: barHeight)

    enum Edge: Equatable {
        case left, right, bottom, bottomLeft, bottomRight
        var movesLeft: Bool { self == .left || self == .bottomLeft }
        var movesRight: Bool { self == .right || self == .bottomRight }
        var movesBottom: Bool { self != .left && self != .right }
    }

    /// Its card in the island's Controls settings turns the whole mini player
    /// off: its tile, its floating button and its place in the player's menu.
    static func isOn(in defaults: UserDefaults = .standard) -> Bool {
        NotchSupport.controls(in: defaults).contains(.miniPlayer)
    }

    /// The page it opens on: the player chosen in the island when that is one
    /// of its sites, and YouTube otherwise.
    static func startPage(choice: String = NotchPreferredPlayer.choice()) -> URL {
        sites.contains { $0.bundleID == choice } ? URL(string: choice)!
            : URL(string: sites[0].bundleID)!
    }

    /// Pages stay on the web: a link that would open another app is refused.
    static func allows(_ url: URL?) -> Bool {
        guard let scheme = url?.scheme?.lowercased() else { return false }
        return ["https", "http", "about", "blob", "data"].contains(scheme)
    }

    static func isLarge(_ size: CGSize) -> Bool { size.width >= (small.width + large.width) / 2 }

    static func otherSize(than size: CGSize) -> CGSize { isLarge(size) ? small : large }

    /// Where the player may go: under the menu bar and the camera, also when
    /// the menu bar hides itself and the island still sits at the top.
    static func area(screen: CGRect, visible: CGRect, safeTop: CGFloat, barThickness: CGFloat) -> CGRect {
        let hidden = visible.maxY >= screen.maxY - 1
        let top = min(visible.maxY, screen.maxY - max(safeTop, hidden ? barThickness : 0))
        return CGRect(x: visible.minX, y: visible.minY, width: visible.width, height: max(0, top - visible.minY))
    }

    /// `size` hanging from the top of `area`, centered on `position`, which
    /// goes from 0 at the left to 1 at the right, and kept inside it.
    static func docked(_ size: CGSize, at position: Double, in area: CGRect) -> CGRect {
        let width = min(size.width, area.width), height = min(size.height, area.height)
        let center = area.minX + area.width * (position.isFinite ? position : 0.5)
        return CGRect(x: min(max(center - width / 2, area.minX), area.maxX - width), y: area.maxY - height,
                      width: width, height: height)
    }

    static func position(of frame: CGRect, in area: CGRect) -> Double {
        area.width > 0 ? min(max((frame.midX - area.minX) / area.width, 0), 1) : 0.5
    }

    /// `start` after its edge moved by `offset`, in screen coordinates. The top
    /// and the opposite side stay where they are.
    static func resized(_ start: CGRect, edge: Edge, by offset: CGSize, in area: CGRect) -> CGRect {
        var frame = start
        if edge.movesLeft || edge.movesRight {
            let room = edge.movesLeft ? start.maxX - area.minX : area.maxX - start.minX
            let width = start.width + (edge.movesLeft ? -offset.width : offset.width)
            frame.size.width = min(max(width, minimum.width), max(room, start.width))
            if edge.movesLeft { frame.origin.x = start.maxX - frame.width }
        }
        if edge.movesBottom {
            frame.size.height = min(max(start.height - offset.height, minimum.height), max(area.height, start.height))
            frame.origin.y = start.maxY - frame.height
        }
        return frame
    }

    /// The edge under a point of the window, measured from its lower left
    /// corner, or nil over the bar and the page.
    static func edge(at point: CGPoint, in size: CGSize) -> Edge? {
        let corner: CGFloat = 40
        if point.y <= bottomMargin {
            return point.x <= corner ? .bottomLeft : point.x >= size.width - corner ? .bottomRight : .bottom
        }
        guard point.y < size.height - barHeight else { return nil }
        if point.x <= sideMargin { return point.y <= corner ? .bottomLeft : .left }
        if point.x >= size.width - sideMargin { return point.y <= corner ? .bottomRight : .right }
        return nil
    }

    enum Playback: String { case none, playing, paused }

    /// Reports when the page's sound or video starts and stops, so the folded
    /// tab shows the right button. Nothing runs between those moments.
    static let playbackMessage = "miniPlayerPlayback"
    static let playbackObserverScript = """
        (() => {
          const report = () => {
            const media = [...document.querySelectorAll('video, audio')].filter(m => m.currentSrc || m.srcObject);
            const playing = media.some(m => !m.paused && !m.ended);
            window.webkit.messageHandlers.\(playbackMessage).postMessage(playing ? 'playing' : media.length ? 'paused' : 'none');
          };
          for (const name of ['play', 'pause', 'ended', 'emptied', 'loadedmetadata']) document.addEventListener(name, report, true);
          // A video taken off the page stops without telling the document.
          document.addEventListener('play', e => e.target.addEventListener('pause', report, { once: true }), true);
        })()
        """

    /// Pauses everything that plays, or resumes what was paused last.
    static let playPauseScript = """
        (() => {
          const key = '__macutilsPaused';
          const media = [...document.querySelectorAll('video, audio')];
          const playing = media.filter(m => !m.paused && !m.ended);
          if (playing.length) { window[key] = playing; playing.forEach(m => m.pause()); return; }
          const area = m => { const r = m.getBoundingClientRect(); return r.width * r.height; };
          const last = (window[key] || []).filter(m => m.isConnected);
          const next = last.length ? last : media.filter(m => m.currentSrc || m.srcObject).sort((a, b) => area(b) - area(a)).slice(0, 1);
          next.forEach(m => { const started = m.play(); if (started) started.catch(() => {}); });
        })()
        """

    /// Lets the page's largest video cover the window, with the system's own
    /// controls, and puts the page back as it was.
    static func videoOnlyScript(_ on: Bool) -> String {
        """
        (() => {
          const key = '__macutilsVideoOnly';
          if (window[key]) { window[key](); delete window[key]; }
          if (!\(on)) return true;
          const area = v => { const r = v.getBoundingClientRect(); return r.width * r.height; };
          const videos = [...document.querySelectorAll('video')].filter(v => area(v) > 0);
          if (!videos.length) return false;
          const video = videos.sort((a, b) => (a.paused - b.paused) || (area(b) - area(a)))[0];
          const saved = [];
          const set = (node, values) => {
            saved.push([node, node.getAttribute('style')]);
            for (const name in values) node.style.setProperty(name, values[name], 'important');
          };
          for (let node = video.parentElement; node && node !== document.documentElement; node = node.parentElement) {
            set(node, { transform: 'none', filter: 'none', perspective: 'none', contain: 'none', 'will-change': 'auto',
                        'clip-path': 'none', 'backdrop-filter': 'none', 'container-type': 'normal', opacity: '1',
                        overflow: 'visible', 'z-index': '2147483647' });
          }
          set(document.documentElement, { overflow: 'hidden' });
          const controls = video.controls;
          video.controls = true;
          set(video, { position: 'fixed', inset: '0', width: '100vw', height: '100vh', 'max-width': 'none', 'max-height': 'none',
                       margin: '0', transform: 'none', 'object-fit': 'contain', background: '#000', 'z-index': '2147483647' });
          window[key] = () => {
            video.controls = controls;
            for (const [node, style] of saved.reverse()) {
              if (style === null) node.removeAttribute('style'); else node.setAttribute('style', style);
            }
          };
          return true;
        })()
        """
    }
}
