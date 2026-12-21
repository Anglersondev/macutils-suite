// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// Translate from screen: select an area, the text in it is read and translated on the Mac.
struct ScreenTranslateStrings {
    let title: String
    let hubDescription: String
    let panelCaption: String
    let targetLanguage: String
    let sameAsApp: String
    let original: String
    let copyTranslation: String
    let copyOriginal: String
    let close: String
    let translating: String
    let noText: String
    let failed: String
    let needsNewerMacOS: String
    let selectHint: String

    static func localized(_ language: AppLanguage) -> ScreenTranslateStrings {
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

    static let enUS = ScreenTranslateStrings(
        title: "Translate from Screen",
        hubDescription: "Select a piece of the screen and see its text translated right away, offline, with macOS’s own translation.",
        panelCaption: "Select text to translate",
        targetLanguage: "Translate to",
        sameAsApp: "Same as the app",
        original: "Original",
        copyTranslation: "Copy translation",
        copyOriginal: "Copy original",
        close: "Close",
        translating: "Translating…",
        noText: "No text found in that area.",
        failed: "Couldn’t translate. Download the language in System Settings > General > Language & Region > Translation Languages.",
        needsNewerMacOS: "Translation needs macOS 15 or later. The text was copied.",
        selectHint: "Drag over the text you want to translate. Esc cancels."
    )

    static let ptBR = ScreenTranslateStrings(
        title: "Traduzir da tela",
        hubDescription: "Selecione um pedaço da tela e veja o texto traduzido na hora, sem internet, com a tradução do próprio macOS.",
        panelCaption: "Selecione um texto para traduzir",
        targetLanguage: "Traduzir para",
        sameAsApp: "Igual ao app",
        original: "Original",
        copyTranslation: "Copiar tradução",
        copyOriginal: "Copiar original",
        close: "Fechar",
        translating: "Traduzindo…",
        noText: "Nenhum texto encontrado nessa área.",
        failed: "Não deu para traduzir. Baixe o idioma em Ajustes do Sistema > Geral > Idioma e Região > Idiomas da Tradução.",
        needsNewerMacOS: "A tradução precisa do macOS 15 ou mais novo. O texto foi copiado.",
        selectHint: "Arraste sobre o texto que você quer traduzir. Esc cancela."
    )

    static let tr = ScreenTranslateStrings(
        title: "Ekrandan Çevir",
        hubDescription: "Ekranın bir parçasını seçin ve metnini hemen, çevrimdışı, macOS’un kendi çevirisiyle görün.",
        panelCaption: "Çevirmek için metin seçin",
        targetLanguage: "Çevrilecek dil",
        sameAsApp: "Uygulamayla aynı",
        original: "Orijinal",
        copyTranslation: "Çeviriyi kopyala",
        copyOriginal: "Orijinali kopyala",
        close: "Kapat",
        translating: "Çevriliyor…",
        noText: "Bu alanda metin bulunamadı.",
        failed: "Çevrilemedi. Dili Sistem Ayarları > Genel > Dil ve Bölge > Çeviri Dilleri’nden indirin.",
        needsNewerMacOS: "Çeviri için macOS 15 veya üstü gerekir. Metin kopyalandı.",
        selectHint: "Çevirmek istediğiniz metnin üzerine sürükleyin. Esc iptal eder."
    )

    static let ru = ScreenTranslateStrings(
        title: "Перевод с экрана",
        hubDescription: "Выделите часть экрана и сразу увидите перевод текста — без интернета, встроенным переводчиком macOS.",
        panelCaption: "Выделите текст для перевода",
        targetLanguage: "Переводить на",
        sameAsApp: "Как в приложении",
        original: "Оригинал",
        copyTranslation: "Скопировать перевод",
        copyOriginal: "Скопировать оригинал",
        close: "Закрыть",
        translating: "Перевод…",
        noText: "В этой области нет текста.",
        failed: "Не удалось перевести. Загрузите язык в Системных настройках > Основные > Язык и регион > Языки перевода.",
        needsNewerMacOS: "Для перевода нужна macOS 15 или новее. Текст скопирован.",
        selectHint: "Выделите текст, который хотите перевести. Esc — отмена."
    )

    static let es = ScreenTranslateStrings(
        title: "Traducir de la pantalla",
        hubDescription: "Selecciona un trozo de la pantalla y mira su texto traducido al instante, sin internet, con la traducción del propio macOS.",
        panelCaption: "Selecciona un texto para traducir",
        targetLanguage: "Traducir a",
        sameAsApp: "Igual que la app",
        original: "Original",
        copyTranslation: "Copiar traducción",
        copyOriginal: "Copiar original",
        close: "Cerrar",
        translating: "Traduciendo…",
        noText: "No se encontró texto en esa área.",
        failed: "No se pudo traducir. Descarga el idioma en Ajustes del Sistema > General > Idioma y región > Idiomas de traducción.",
        needsNewerMacOS: "La traducción necesita macOS 15 o posterior. Se copió el texto.",
        selectHint: "Arrastra sobre el texto que quieres traducir. Esc cancela."
    )

    static let sk = ScreenTranslateStrings(
        title: "Preložiť z obrazovky",
        hubDescription: "Vyberte časť obrazovky a hneď uvidíte preklad textu, offline, vlastným prekladom macOS.",
        panelCaption: "Vyberte text na preklad",
        targetLanguage: "Preložiť do",
        sameAsApp: "Ako aplikácia",
        original: "Originál",
        copyTranslation: "Kopírovať preklad",
        copyOriginal: "Kopírovať originál",
        close: "Zavrieť",
        translating: "Prekladá sa…",
        noText: "V tejto oblasti sa nenašiel žiadny text.",
        failed: "Preklad sa nepodaril. Stiahnite jazyk v Nastaveniach systému > Všeobecné > Jazyk a oblasť > Jazyky prekladu.",
        needsNewerMacOS: "Preklad vyžaduje macOS 15 alebo novší. Text bol skopírovaný.",
        selectHint: "Potiahnite cez text, ktorý chcete preložiť. Esc zruší."
    )

    static let de = ScreenTranslateStrings(
        title: "Vom Bildschirm übersetzen",
        hubDescription: "Wähle einen Bildschirmbereich und sieh den Text sofort übersetzt, offline, mit der Übersetzung von macOS.",
        panelCaption: "Text zum Übersetzen auswählen",
        targetLanguage: "Übersetzen in",
        sameAsApp: "Wie die App",
        original: "Original",
        copyTranslation: "Übersetzung kopieren",
        copyOriginal: "Original kopieren",
        close: "Schließen",
        translating: "Wird übersetzt …",
        noText: "In diesem Bereich wurde kein Text gefunden.",
        failed: "Übersetzen nicht möglich. Lade die Sprache unter Systemeinstellungen > Allgemein > Sprache & Region > Übersetzungssprachen.",
        needsNewerMacOS: "Die Übersetzung braucht macOS 15 oder neuer. Der Text wurde kopiert.",
        selectHint: "Ziehe über den Text, den du übersetzen willst. Esc bricht ab."
    )

    static let fr = ScreenTranslateStrings(
        title: "Traduire depuis l’écran",
        hubDescription: "Sélectionnez une partie de l’écran et voyez son texte traduit tout de suite, hors ligne, avec la traduction de macOS.",
        panelCaption: "Sélectionnez un texte à traduire",
        targetLanguage: "Traduire en",
        sameAsApp: "Comme l’app",
        original: "Original",
        copyTranslation: "Copier la traduction",
        copyOriginal: "Copier l’original",
        close: "Fermer",
        translating: "Traduction…",
        noText: "Aucun texte trouvé dans cette zone.",
        failed: "Traduction impossible. Téléchargez la langue dans Réglages Système > Général > Langue et région > Langues de traduction.",
        needsNewerMacOS: "La traduction nécessite macOS 15 ou ultérieur. Le texte a été copié.",
        selectHint: "Faites glisser sur le texte à traduire. Échap annule."
    )

    static let it = ScreenTranslateStrings(
        title: "Traduci dallo schermo",
        hubDescription: "Seleziona una parte dello schermo e vedi subito il testo tradotto, offline, con la traduzione di macOS.",
        panelCaption: "Seleziona un testo da tradurre",
        targetLanguage: "Traduci in",
        sameAsApp: "Come l’app",
        original: "Originale",
        copyTranslation: "Copia traduzione",
        copyOriginal: "Copia originale",
        close: "Chiudi",
        translating: "Traduzione…",
        noText: "Nessun testo trovato in quest’area.",
        failed: "Impossibile tradurre. Scarica la lingua in Impostazioni di Sistema > Generali > Lingua e Zona > Lingue di traduzione.",
        needsNewerMacOS: "La traduzione richiede macOS 15 o successivo. Il testo è stato copiato.",
        selectHint: "Trascina sul testo che vuoi tradurre. Esc annulla."
    )

    static let ja = ScreenTranslateStrings(
        title: "画面から翻訳",
        hubDescription: "画面の一部を選ぶと、そのテキストをmacOS内蔵の翻訳でオフラインのまますぐに翻訳します。",
        panelCaption: "翻訳するテキストを選択",
        targetLanguage: "翻訳先",
        sameAsApp: "アプリと同じ",
        original: "原文",
        copyTranslation: "訳文をコピー",
        copyOriginal: "原文をコピー",
        close: "閉じる",
        translating: "翻訳中…",
        noText: "その範囲にテキストが見つかりません。",
        failed: "翻訳できませんでした。システム設定 > 一般 > 言語と地域 > 翻訳言語 で言語をダウンロードしてください。",
        needsNewerMacOS: "翻訳にはmacOS 15以降が必要です。テキストはコピーしました。",
        selectHint: "翻訳したいテキストの上をドラッグしてください。Escでキャンセルします。"
    )

    static let ko = ScreenTranslateStrings(
        title: "화면에서 번역",
        hubDescription: "화면 일부를 선택하면 macOS 자체 번역으로 인터넷 없이 텍스트를 바로 번역해 보여 줍니다.",
        panelCaption: "번역할 텍스트 선택",
        targetLanguage: "번역할 언어",
        sameAsApp: "앱과 동일",
        original: "원문",
        copyTranslation: "번역 복사",
        copyOriginal: "원문 복사",
        close: "닫기",
        translating: "번역 중…",
        noText: "이 영역에서 텍스트를 찾지 못했습니다.",
        failed: "번역하지 못했습니다. 시스템 설정 > 일반 > 언어 및 지역 > 번역 언어에서 언어를 다운로드하세요.",
        needsNewerMacOS: "번역하려면 macOS 15 이상이 필요합니다. 텍스트를 복사했습니다.",
        selectHint: "번역할 텍스트 위로 드래그하세요. Esc로 취소합니다."
    )

    static let uk = ScreenTranslateStrings(
        title: "Переклад з екрана",
        hubDescription: "Виділіть частину екрана й одразу побачите переклад тексту — без інтернету, вбудованим перекладачем macOS.",
        panelCaption: "Виділіть текст для перекладу",
        targetLanguage: "Перекладати на",
        sameAsApp: "Як у програмі",
        original: "Оригінал",
        copyTranslation: "Скопіювати переклад",
        copyOriginal: "Скопіювати оригінал",
        close: "Закрити",
        translating: "Переклад…",
        noText: "У цій області немає тексту.",
        failed: "Не вдалося перекласти. Завантажте мову в Системних параметрах > Загальні > Мова та регіон > Мови перекладу.",
        needsNewerMacOS: "Для перекладу потрібна macOS 15 або новіша. Текст скопійовано.",
        selectHint: "Виділіть текст, який хочете перекласти. Esc — скасувати."
    )

    static let zhHans = ScreenTranslateStrings(
        title: "从屏幕翻译",
        hubDescription: "选择屏幕上的一部分，即可离线使用 macOS 自带的翻译立即查看文字译文。",
        panelCaption: "选择要翻译的文字",
        targetLanguage: "翻译为",
        sameAsApp: "与 App 相同",
        original: "原文",
        copyTranslation: "拷贝译文",
        copyOriginal: "拷贝原文",
        close: "关闭",
        translating: "正在翻译…",
        noText: "此区域中没有找到文字。",
        failed: "无法翻译。请在“系统设置” > “通用” > “语言与地区” > “翻译语言”中下载该语言。",
        needsNewerMacOS: "翻译需要 macOS 15 或更高版本。文字已拷贝。",
        selectHint: "拖过你想翻译的文字。按 Esc 取消。"
    )

    static let zhTW = ScreenTranslateStrings(
        title: "從螢幕翻譯",
        hubDescription: "選取螢幕上的一部分，即可離線使用 macOS 內建的翻譯立即查看文字譯文。",
        panelCaption: "選取要翻譯的文字",
        targetLanguage: "翻譯為",
        sameAsApp: "與 App 相同",
        original: "原文",
        copyTranslation: "拷貝譯文",
        copyOriginal: "拷貝原文",
        close: "關閉",
        translating: "正在翻譯⋯",
        noText: "此區域中找不到文字。",
        failed: "無法翻譯。請在「系統設定」>「一般」>「語言與地區」>「翻譯語言」中下載該語言。",
        needsNewerMacOS: "翻譯需要 macOS 15 或以上版本。文字已拷貝。",
        selectHint: "拖過你想翻譯的文字。按 Esc 取消。"
    )

    static let zhHK = zhTW
}
