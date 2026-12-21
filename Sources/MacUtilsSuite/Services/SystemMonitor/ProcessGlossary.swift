// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson
//
// The glossary data (Resources/Glossary) comes from Performance Monitor,
// Copyright (c) 2026 inequitas, MIT License. See THIRD_PARTY_NOTICES.md.

import Foundation

/// Plain-language names for background processes: `mds_stores` reads as
/// "Spotlight indexing", with one line on what it does and whether a high
/// reading is expected. Loaded on first use and only for the current language,
/// so a Mac that never opens a process list never pays for it.
final class ProcessGlossary {
    struct Entry {
        let title: String
        let description: String
        let expectedHigh: Bool
    }

    static let shared = ProcessGlossary()

    private let lock = NSLock()
    private var loadedLanguage: String?
    private var byName: [String: Entry] = [:]
    private var bySuffix: [(suffix: String, entry: Entry)] = []

    /// Glossary file for an interface language.
    static func fileLanguage(for language: AppLanguage) -> String {
        switch language {
        case .enUS: return "en"
        case .ptBR: return "pt-BR"
        case .tr: return "tr"
        case .ru: return "ru"
        case .es: return "es"
        case .sk: return "sk"
        case .de: return "de"
        case .fr: return "fr"
        case .it: return "it"
        case .ja: return "ja"
        case .ko: return "ko"
        case .uk: return "uk"
        case .zhHans: return "zh-Hans"
        case .zhTW: return "zh-TW"
        case .zhHK: return "zh-HK"
        // No glossary yet; the loader falls back to English.
        case .nl: return "nl"
        case .cs: return "cs"
        case .ca: return "ca"
        }
    }

    func entry(for processName: String, language: AppLanguage) -> Entry? {
        lock.lock(); defer { lock.unlock() }
        let code = Self.fileLanguage(for: language)
        if loadedLanguage != code { load(code) }
        if let exact = byName[processName] { return exact }
        return bySuffix.first { processName.hasSuffix($0.suffix) }?.entry
    }

    /// Tooltip for a process row: the raw name, then what it is.
    func tooltip(for processName: String, language: AppLanguage) -> String {
        guard let entry = entry(for: processName, language: language) else { return processName }
        return "\(processName): \(entry.title)\n\(entry.description)"
    }

    private func load(_ code: String) {
        loadedLanguage = code
        byName = [:]
        bySuffix = []
        let url = Bundle.main.url(forResource: "glossary.\(code)", withExtension: "json", subdirectory: "Glossary")
            ?? Bundle.main.url(forResource: "glossary.en", withExtension: "json", subdirectory: "Glossary")
        guard let url, let data = try? Data(contentsOf: url),
              let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let entries = root["entries"] as? [[String: Any]] else { return }
        for raw in entries {
            guard let match = raw["match"] as? [String: Any],
                  let title = raw["title"] as? String,
                  let description = raw["description"] as? String else { continue }
            let entry = Entry(title: title, description: description,
                              expectedHigh: raw["expectedHigh"] as? Bool ?? false)
            if let name = match["name"] as? String {
                byName[name] = entry
            } else if let suffix = match["nameSuffix"] as? String {
                bySuffix.append((suffix, entry))
            }
        }
        // Longest suffix first, so " Helper (Renderer)" wins over " Helper".
        bySuffix.sort { $0.suffix.count > $1.suffix.count }
    }
}
