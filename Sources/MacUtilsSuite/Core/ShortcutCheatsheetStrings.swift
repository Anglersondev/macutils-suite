// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// The shortcut cheat sheet: hold Command to see every keyboard shortcut of the app in front.
struct ShortcutCheatsheetStrings {
    let title: String
    let hubDescription: String
    let panelCaption: String
    let holdCommand: String
    let holdDelay: String
    let delayShort: String
    let delayMedium: String
    let delayLong: String
    let holdCaption: String
    let empty: String
    let needsAccessibility: String
    let open: String

    static func localized(_ language: AppLanguage) -> ShortcutCheatsheetStrings {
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

    static let enUS = ShortcutCheatsheetStrings(
        title: "Shortcut Cheat Sheet",
        hubDescription: "Hold ⌘ for a moment to see every keyboard shortcut of the app in front.",
        panelCaption: "Shortcuts of the app in front",
        holdCommand: "Show when holding ⌘",
        holdDelay: "Hold for",
        delayShort: "Short",
        delayMedium: "Normal",
        delayLong: "Long",
        holdCaption: "Let go of ⌘ to close it. Pressing any other key cancels it.",
        empty: "This app has no shortcuts in its menus.",
        needsAccessibility: "To read app menus, allow MacUtils Suite in Accessibility.",
        open: "Show shortcuts now"
    )

    static let ptBR = ShortcutCheatsheetStrings(
        title: "Central de atalhos",
        hubDescription: "Segure ⌘ por um instante e veja todos os atalhos de teclado do app que está na frente.",
        panelCaption: "Atalhos do app da frente",
        holdCommand: "Mostrar ao segurar ⌘",
        holdDelay: "Tempo segurando",
        delayShort: "Rápido",
        delayMedium: "Normal",
        delayLong: "Demorado",
        holdCaption: "Solte o ⌘ para fechar. Apertar qualquer outra tecla cancela.",
        empty: "Este app não tem atalhos nos menus.",
        needsAccessibility: "Para ler os menus dos apps, permita o MacUtils Suite em Acessibilidade.",
        open: "Mostrar atalhos agora"
    )

    static let tr = ShortcutCheatsheetStrings(
        title: "Kısayol Rehberi",
        hubDescription: "Öndeki uygulamanın tüm klavye kısayollarını görmek için ⌘ tuşunu bir an basılı tutun.",
        panelCaption: "Öndeki uygulamanın kısayolları",
        holdCommand: "⌘ basılı tutulunca göster",
        holdDelay: "Basılı tutma süresi",
        delayShort: "Kısa",
        delayMedium: "Normal",
        delayLong: "Uzun",
        holdCaption: "Kapatmak için ⌘ tuşunu bırakın. Başka bir tuşa basmak iptal eder.",
        empty: "Bu uygulamanın menülerinde kısayol yok.",
        needsAccessibility: "Uygulama menülerini okumak için Erişilebilirlik’te MacUtils Suite’e izin verin.",
        open: "Kısayolları şimdi göster"
    )

    static let ru = ShortcutCheatsheetStrings(
        title: "Шпаргалка по сочетаниям",
        hubDescription: "Удерживайте ⌘ мгновение, чтобы увидеть все сочетания клавиш приложения на переднем плане.",
        panelCaption: "Сочетания клавиш активного приложения",
        holdCommand: "Показывать при удержании ⌘",
        holdDelay: "Удерживать",
        delayShort: "Коротко",
        delayMedium: "Обычно",
        delayLong: "Долго",
        holdCaption: "Отпустите ⌘, чтобы закрыть. Нажатие любой другой клавиши отменяет показ.",
        empty: "В меню этого приложения нет сочетаний клавиш.",
        needsAccessibility: "Чтобы читать меню приложений, разрешите MacUtils Suite в разделе «Универсальный доступ».",
        open: "Показать сочетания сейчас"
    )

    static let es = ShortcutCheatsheetStrings(
        title: "Chuleta de atajos",
        hubDescription: "Mantén ⌘ un momento para ver todos los atajos de teclado de la app que está al frente.",
        panelCaption: "Atajos de la app al frente",
        holdCommand: "Mostrar al mantener ⌘",
        holdDelay: "Tiempo pulsado",
        delayShort: "Corto",
        delayMedium: "Normal",
        delayLong: "Largo",
        holdCaption: "Suelta ⌘ para cerrarla. Pulsar cualquier otra tecla la cancela.",
        empty: "Esta app no tiene atajos en sus menús.",
        needsAccessibility: "Para leer los menús de las apps, permite MacUtils Suite en Accesibilidad.",
        open: "Mostrar atajos ahora"
    )

    static let sk = ShortcutCheatsheetStrings(
        title: "Prehľad skratiek",
        hubDescription: "Podržte chvíľu ⌘ a uvidíte všetky klávesové skratky aplikácie v popredí.",
        panelCaption: "Skratky aplikácie v popredí",
        holdCommand: "Zobraziť pri podržaní ⌘",
        holdDelay: "Dĺžka podržania",
        delayShort: "Krátko",
        delayMedium: "Normálne",
        delayLong: "Dlho",
        holdCaption: "Pustením ⌘ prehľad zavriete. Stlačenie inej klávesy ho zruší.",
        empty: "Táto aplikácia nemá v menu žiadne skratky.",
        needsAccessibility: "Ak chcete čítať menu aplikácií, povoľte MacUtils Suite v časti Prístupnosť.",
        open: "Zobraziť skratky teraz"
    )

    static let de = ShortcutCheatsheetStrings(
        title: "Kurzbefehl-Übersicht",
        hubDescription: "Halte ⌘ kurz gedrückt, um alle Tastaturkurzbefehle der App im Vordergrund zu sehen.",
        panelCaption: "Kurzbefehle der App im Vordergrund",
        holdCommand: "Beim Halten von ⌘ anzeigen",
        holdDelay: "Haltedauer",
        delayShort: "Kurz",
        delayMedium: "Normal",
        delayLong: "Lang",
        holdCaption: "Lass ⌘ los, um sie zu schließen. Jede andere Taste bricht ab.",
        empty: "Diese App hat keine Kurzbefehle in ihren Menüs.",
        needsAccessibility: "Erlaube MacUtils Suite unter Bedienungshilfen, um App-Menüs zu lesen.",
        open: "Kurzbefehle jetzt zeigen"
    )

    static let fr = ShortcutCheatsheetStrings(
        title: "Aide-mémoire des raccourcis",
        hubDescription: "Maintenez ⌘ un instant pour voir tous les raccourcis clavier de l’app au premier plan.",
        panelCaption: "Raccourcis de l’app au premier plan",
        holdCommand: "Afficher en maintenant ⌘",
        holdDelay: "Durée d’appui",
        delayShort: "Courte",
        delayMedium: "Normale",
        delayLong: "Longue",
        holdCaption: "Relâchez ⌘ pour fermer. Appuyer sur une autre touche annule.",
        empty: "Cette app n’a aucun raccourci dans ses menus.",
        needsAccessibility: "Pour lire les menus des apps, autorisez MacUtils Suite dans Accessibilité.",
        open: "Afficher les raccourcis maintenant"
    )

    static let it = ShortcutCheatsheetStrings(
        title: "Promemoria scorciatoie",
        hubDescription: "Tieni premuto ⌘ un attimo per vedere tutte le scorciatoie da tastiera dell’app in primo piano.",
        panelCaption: "Scorciatoie dell’app in primo piano",
        holdCommand: "Mostra tenendo premuto ⌘",
        holdDelay: "Durata pressione",
        delayShort: "Breve",
        delayMedium: "Normale",
        delayLong: "Lunga",
        holdCaption: "Rilascia ⌘ per chiudere. Premere un altro tasto annulla.",
        empty: "Questa app non ha scorciatoie nei menu.",
        needsAccessibility: "Per leggere i menu delle app, consenti MacUtils Suite in Accessibilità.",
        open: "Mostra scorciatoie ora"
    )

    static let ja = ShortcutCheatsheetStrings(
        title: "ショートカット一覧",
        hubDescription: "⌘を少し押し続けると、最前面のアプリのキーボードショートカットをすべて表示します。",
        panelCaption: "最前面のアプリのショートカット",
        holdCommand: "⌘を押し続けると表示",
        holdDelay: "押す長さ",
        delayShort: "短い",
        delayMedium: "標準",
        delayLong: "長い",
        holdCaption: "⌘を離すと閉じます。ほかのキーを押すとキャンセルされます。",
        empty: "このアプリのメニューにはショートカットがありません。",
        needsAccessibility: "アプリのメニューを読むには、アクセシビリティでMacUtils Suiteを許可してください。",
        open: "今すぐショートカットを表示"
    )

    static let ko = ShortcutCheatsheetStrings(
        title: "단축키 모음",
        hubDescription: "⌘를 잠시 누르고 있으면 맨 앞 앱의 모든 키보드 단축키를 보여 줍니다.",
        panelCaption: "맨 앞 앱의 단축키",
        holdCommand: "⌘를 누르고 있으면 표시",
        holdDelay: "누르는 시간",
        delayShort: "짧게",
        delayMedium: "보통",
        delayLong: "길게",
        holdCaption: "⌘를 떼면 닫힙니다. 다른 키를 누르면 취소됩니다.",
        empty: "이 앱의 메뉴에는 단축키가 없습니다.",
        needsAccessibility: "앱 메뉴를 읽으려면 손쉬운 사용에서 MacUtils Suite를 허용하세요.",
        open: "지금 단축키 보기"
    )

    static let uk = ShortcutCheatsheetStrings(
        title: "Шпаргалка поєднань клавіш",
        hubDescription: "Утримуйте ⌘ мить, щоб побачити всі поєднання клавіш програми на передньому плані.",
        panelCaption: "Поєднання клавіш активної програми",
        holdCommand: "Показувати під час утримання ⌘",
        holdDelay: "Утримувати",
        delayShort: "Коротко",
        delayMedium: "Звичайно",
        delayLong: "Довго",
        holdCaption: "Відпустіть ⌘, щоб закрити. Натискання будь-якої іншої клавіші скасовує показ.",
        empty: "У меню цієї програми немає поєднань клавіш.",
        needsAccessibility: "Щоб читати меню програм, дозвольте MacUtils Suite у розділі «Доступність».",
        open: "Показати поєднання зараз"
    )

    static let zhHans = ShortcutCheatsheetStrings(
        title: "快捷键一览",
        hubDescription: "按住 ⌘ 片刻，即可查看最前方 App 的所有键盘快捷键。",
        panelCaption: "最前方 App 的快捷键",
        holdCommand: "按住 ⌘ 时显示",
        holdDelay: "按住时长",
        delayShort: "短",
        delayMedium: "标准",
        delayLong: "长",
        holdCaption: "松开 ⌘ 即可关闭。按下其他任意键会取消。",
        empty: "此 App 的菜单中没有快捷键。",
        needsAccessibility: "要读取 App 菜单，请在“辅助功能”中允许 MacUtils Suite。",
        open: "立即显示快捷键"
    )

    static let zhTW = ShortcutCheatsheetStrings(
        title: "快速鍵一覽",
        hubDescription: "按住 ⌘ 片刻，即可查看最前方 App 的所有鍵盤快速鍵。",
        panelCaption: "最前方 App 的快速鍵",
        holdCommand: "按住 ⌘ 時顯示",
        holdDelay: "按住時間",
        delayShort: "短",
        delayMedium: "標準",
        delayLong: "長",
        holdCaption: "放開 ⌘ 即可關閉。按下其他任意鍵會取消。",
        empty: "此 App 的選單中沒有快速鍵。",
        needsAccessibility: "若要讀取 App 選單，請在「輔助使用」中允許 MacUtils Suite。",
        open: "立即顯示快速鍵"
    )

    static let zhHK = zhTW
}
