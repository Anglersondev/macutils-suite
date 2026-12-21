// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

/// The Features page's view controls: list or cards, and which category.
struct FeatureHubLayoutStrings {
    let viewAs: String
    let list: String
    let cards: String
    let show: String
    let allCategories: String

    static func localized(_ language: AppLanguage) -> FeatureHubLayoutStrings {
        switch language {
        case .enUS: return enUS
        // Catalan, Czech and Dutch show the English text until it is translated.
        case .nl, .cs, .ca: return enUS
        case .ptBR: return ptBR
        case .tr: return tr
        case .ru: return ru
        case .es: return es
        case .sk: return sk
        case .de: return de
        case .fr: return fr
        case .it: return it
        case .ja: return ja
        case .ko: return ko
        case .uk: return uk
        case .zhHans: return zhHans
        case .zhTW: return zhTW
        case .zhHK: return zhHK
        }
    }

    static let enUS = FeatureHubLayoutStrings(
        viewAs: "View as",
        list: "List",
        cards: "Cards",
        show: "Show",
        allCategories: "All categories"
    )

    static let ptBR = FeatureHubLayoutStrings(
        viewAs: "Ver como",
        list: "Lista",
        cards: "Cartões",
        show: "Mostrar",
        allCategories: "Todas as categorias"
    )

    static let tr = FeatureHubLayoutStrings(
        viewAs: "Görünüm",
        list: "Liste",
        cards: "Kartlar",
        show: "Göster",
        allCategories: "Tüm kategoriler"
    )

    static let ru = FeatureHubLayoutStrings(
        viewAs: "Вид",
        list: "Список",
        cards: "Карточки",
        show: "Показать",
        allCategories: "Все категории"
    )

    static let es = FeatureHubLayoutStrings(
        viewAs: "Ver como",
        list: "Lista",
        cards: "Tarjetas",
        show: "Mostrar",
        allCategories: "Todas las categorías"
    )

    static let sk = FeatureHubLayoutStrings(
        viewAs: "Zobraziť ako",
        list: "Zoznam",
        cards: "Karty",
        show: "Zobraziť",
        allCategories: "Všetky kategórie"
    )

    static let de = FeatureHubLayoutStrings(
        viewAs: "Ansicht",
        list: "Liste",
        cards: "Karten",
        show: "Anzeigen",
        allCategories: "Alle Kategorien"
    )

    static let fr = FeatureHubLayoutStrings(
        viewAs: "Afficher en",
        list: "Liste",
        cards: "Cartes",
        show: "Afficher",
        allCategories: "Toutes les catégories"
    )

    static let it = FeatureHubLayoutStrings(
        viewAs: "Vista",
        list: "Elenco",
        cards: "Schede",
        show: "Mostra",
        allCategories: "Tutte le categorie"
    )

    static let ja = FeatureHubLayoutStrings(
        viewAs: "表示",
        list: "リスト",
        cards: "カード",
        show: "表示する項目",
        allCategories: "すべてのカテゴリ"
    )

    static let ko = FeatureHubLayoutStrings(
        viewAs: "보기",
        list: "목록",
        cards: "카드",
        show: "표시",
        allCategories: "모든 카테고리"
    )

    static let uk = FeatureHubLayoutStrings(
        viewAs: "Вигляд",
        list: "Список",
        cards: "Картки",
        show: "Показати",
        allCategories: "Усі категорії"
    )

    static let zhHans = FeatureHubLayoutStrings(
        viewAs: "显示方式",
        list: "列表",
        cards: "卡片",
        show: "显示",
        allCategories: "所有类别"
    )

    static let zhTW = FeatureHubLayoutStrings(
        viewAs: "顯示方式",
        list: "列表",
        cards: "卡片",
        show: "顯示",
        allCategories: "所有類別"
    )

    static let zhHK = zhTW
}
