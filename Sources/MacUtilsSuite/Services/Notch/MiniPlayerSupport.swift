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
    static let small = CGSize(width: 440, height: 290)
    static let large = CGSize(width: 860, height: 530)
    static let minimum = CGSize(width: 300, height: 200)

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

    /// The other size, held at the corner nearest the window's own and kept on screen.
    static func resized(_ frame: CGRect, in visible: CGRect) -> CGRect {
        let target = isLarge(frame.size) ? small : large
        let size = CGSize(width: min(target.width, visible.width), height: min(target.height, visible.height))
        let x = frame.midX > visible.midX ? frame.maxX - size.width : frame.minX
        let y = frame.midY > visible.midY ? frame.maxY - size.height : frame.minY
        return CGRect(x: min(max(x, visible.minX), visible.maxX - size.width),
                      y: min(max(y, visible.minY), visible.maxY - size.height), width: size.width, height: size.height)
    }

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
