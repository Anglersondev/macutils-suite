// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint
// Modifications Copyright (C) 2026 Anglerson

import AppKit

/// The music app or site the island opens when nothing is playing and a
/// playback button or the cover is clicked. Opening it never starts playback.
enum NotchPreferredPlayer {
    /// Stored when the choice is left to the island.
    static let automatic = ""
    static let known = ["com.spotify.client", "com.apple.Music"]
    /// Music sites. A site is stored as its address and opens in the default
    /// browser, or in its web app where macOS sends the link there. Automatic
    /// never picks one.
    static let sites: [Choice] = [
        ("https://music.youtube.com/", "YouTube Music"),
        ("https://www.youtube.com/", "YouTube"),
        ("https://open.spotify.com/", "Spotify Web"),
        ("https://www.deezer.com/", "Deezer Web"),
        ("https://music.amazon.com/", "Amazon Music Web"),
        ("https://soundcloud.com/", "SoundCloud"),
        ("https://tidal.com/", "TIDAL Web"),
    ]
    /// The music app that last played in this launch of the app. Not saved:
    /// it names what the person was listening to, not a setting.
    static var lastPlayed: String?

    static func choice(in defaults: UserDefaults = .standard) -> String {
        let value = defaults.string(forKey: DefaultsKey.notchPreferredPlayer) ?? automatic
        return value.utf8.count <= 256 ? value : automatic
    }

    /// The chosen site, or a chosen player while it is installed. Otherwise the
    /// music app that played last, then Spotify, then Apple Music.
    static func resolve(choice: String, lastPlayed: String?, isInstalled: (String) -> Bool) -> String? {
        if site(for: choice) != nil || (!choice.isEmpty && isInstalled(choice)) { return choice }
        if let lastPlayed, isInstalled(lastPlayed) { return lastPlayed }
        return known.first(where: isInstalled)
    }

    static func current() -> String? {
        resolve(choice: choice(), lastPlayed: lastPlayed) { InstalledApps.url(for: $0) != nil }
    }

    static func remember(_ playback: NotchPlayback?, in sources: [NotchPlaybackSource]) {
        guard let playback, playback.isPlaying, let bundle = playback.track.appBundleIdentifier,
              known.contains(bundle) || sources.contains(where: { $0.bundleIdentifier == bundle && $0.isMusicApp }) else { return }
        lastPlayed = bundle
    }

    /// An app's bundle identifier, or a site's address, and its name.
    typealias Choice = (bundleID: String, name: String)

    /// The address of a choice that is a site. A bundle identifier has no
    /// scheme, and only web addresses are accepted.
    static func site(for choice: String) -> URL? {
        guard choice.contains("://"), let address = MouseButtonAction.webAddress(choice) else { return nil }
        return URL(string: address)
    }

    /// The choice for an address typed in Settings, or nil when it is not one
    /// the island can open.
    static func siteChoice(typed: String) -> String? {
        MouseButtonAction.webAddress(typed).flatMap { $0.utf8.count <= 256 ? $0 : nil }
    }

    /// The choice for an application picked in Settings.
    static func appChoice(path: String) -> String? {
        Bundle(url: URL(fileURLWithPath: path))?.bundleIdentifier
    }

    /// The installed choices are a snapshot. A saved choice stays available
    /// before the scan finishes, when its app is no longer installed, and when
    /// it is an app or a site the person added. Listed sites come separately.
    static func choices(in installed: [Choice], including chosen: String) -> [Choice] {
        guard !chosen.isEmpty, !(installed + sites).contains(where: { $0.bundleID == chosen }) else { return installed }
        return installed + [(chosen, name(for: chosen))]
    }

    /// Scan away from the view's main thread. A task that left the screen
    /// while the scan ran cannot publish its late result.
    static func loadInstalled(using load: @escaping @Sendable () -> [Choice] = { installed() }) async -> [Choice]? {
        guard !Task.isCancelled else { return nil }
        let choices = await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                continuation.resume(returning: load())
            }
        }
        return Task.isCancelled ? nil : choices
    }

    /// The known players that are installed, and any other music app.
    static func installed() -> [Choice] {
        var ids = known.filter { InstalledApps.url(for: $0) != nil }
        for app in InstalledApps.installedApplications(includeSystemApplications: true) {
            guard let id = app.bundleID, !ids.contains(id),
                  Bundle(url: app.url)?.object(forInfoDictionaryKey: "LSApplicationCategoryType") as? String == "public.app-category.music"
            else { continue }
            ids.append(id)
        }
        return ids.map { ($0, InstalledApps.name(for: $0)) }
    }

    /// A listed site's name, another site's host, or the app's name.
    static func name(for id: String) -> String {
        if let listed = sites.first(where: { $0.bundleID == id }) { return listed.name }
        guard let host = site(for: id)?.host else { return InstalledApps.name(for: id) }
        return host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
    }

    /// "Open Spotify", for the tooltip and VoiceOver of what opens it.
    static func openTitle(for id: String) -> String {
        return String(format: FeatureStrings.notchMusicExtras(L10n.shared.language).openNamedPlayer, name(for: id))
    }

    /// Opens the player, once; a second click while it launches is ignored by
    /// Launch Services.
    @discardableResult
    static func open() -> Bool {
        guard let id = current() else { return false }
        if let site = site(for: id) { return NSWorkspace.shared.open(site) }
        guard let url = InstalledApps.url(for: id), Bundle(url: url)?.bundleIdentifier == id else { return false }
        NSWorkspace.shared.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration())
        return true
    }
}
