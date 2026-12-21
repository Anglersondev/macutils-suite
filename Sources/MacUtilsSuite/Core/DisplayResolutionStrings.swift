// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// Screen resolution: every mode each display offers, HiDPI included.
struct DisplayResolutionStrings {
    let title: String
    let hubDescription: String
    let showAll: String
    let showAllCaption: String
    let hidpi: String
    let lowResolution: String
    let current: String
    let keepTitle: String
    let keepFormat: String
    let keep: String
    let revert: String
    let noModes: String

    static func localized(_ language: AppLanguage) -> DisplayResolutionStrings {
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

    static let enUS = DisplayResolutionStrings(
        title: "Screen resolution",
        hubDescription: "Pick any resolution your display supports, including the HiDPI modes System Settings hides.",
        showAll: "Show every resolution",
        showAllCaption: "Includes the HiDPI and low resolution modes System Settings hides.",
        hidpi: "HiDPI",
        lowResolution: "Low resolution",
        current: "Current",
        keepTitle: "Keep this resolution?",
        keepFormat: "It goes back on its own in %d s.",
        keep: "Keep",
        revert: "Go back",
        noModes: "This display offers no other resolution."
    )

    static let ptBR = DisplayResolutionStrings(
        title: "Resolução da tela",
        hubDescription: "Escolha qualquer resolução que a sua tela aceita, inclusive os modos HiDPI que os Ajustes do Sistema escondem.",
        showAll: "Mostrar todas as resoluções",
        showAllCaption: "Inclui os modos HiDPI e de baixa resolução que os Ajustes do Sistema escondem.",
        hidpi: "HiDPI",
        lowResolution: "Baixa resolução",
        current: "Atual",
        keepTitle: "Manter esta resolução?",
        keepFormat: "Ela volta sozinha em %d s.",
        keep: "Manter",
        revert: "Voltar",
        noModes: "Esta tela não oferece outra resolução."
    )

    static let tr = DisplayResolutionStrings(
        title: "Ekran çözünürlüğü",
        hubDescription: "Ekranınızın desteklediği her çözünürlüğü seçin; Sistem Ayarları’nın gizlediği HiDPI modları da dahil.",
        showAll: "Tüm çözünürlükleri göster",
        showAllCaption: "Sistem Ayarları’nın gizlediği HiDPI ve düşük çözünürlük modlarını da içerir.",
        hidpi: "HiDPI",
        lowResolution: "Düşük çözünürlük",
        current: "Geçerli",
        keepTitle: "Bu çözünürlük kalsın mı?",
        keepFormat: "%d sn içinde kendiliğinden geri döner.",
        keep: "Koru",
        revert: "Geri dön",
        noModes: "Bu ekran başka çözünürlük sunmuyor."
    )

    static let ru = DisplayResolutionStrings(
        title: "Разрешение экрана",
        hubDescription: "Выбирайте любое разрешение, которое поддерживает дисплей, включая режимы HiDPI, скрытые в Системных настройках.",
        showAll: "Показывать все разрешения",
        showAllCaption: "Включая режимы HiDPI и низкого разрешения, скрытые в Системных настройках.",
        hidpi: "HiDPI",
        lowResolution: "Низкое разрешение",
        current: "Текущее",
        keepTitle: "Оставить это разрешение?",
        keepFormat: "Оно вернётся само через %d с.",
        keep: "Оставить",
        revert: "Вернуть",
        noModes: "Этот дисплей не предлагает других разрешений."
    )

    static let es = DisplayResolutionStrings(
        title: "Resolución de pantalla",
        hubDescription: "Elige cualquier resolución que admita tu pantalla, incluidos los modos HiDPI que Ajustes del Sistema oculta.",
        showAll: "Mostrar todas las resoluciones",
        showAllCaption: "Incluye los modos HiDPI y de baja resolución que Ajustes del Sistema oculta.",
        hidpi: "HiDPI",
        lowResolution: "Baja resolución",
        current: "Actual",
        keepTitle: "¿Mantener esta resolución?",
        keepFormat: "Vuelve sola en %d s.",
        keep: "Mantener",
        revert: "Volver",
        noModes: "Esta pantalla no ofrece otra resolución."
    )

    static let sk = DisplayResolutionStrings(
        title: "Rozlíšenie obrazovky",
        hubDescription: "Vyberte akékoľvek rozlíšenie, ktoré displej podporuje, vrátane režimov HiDPI, ktoré Systémové nastavenia skrývajú.",
        showAll: "Zobraziť všetky rozlíšenia",
        showAllCaption: "Vrátane režimov HiDPI a nízkeho rozlíšenia, ktoré Systémové nastavenia skrývajú.",
        hidpi: "HiDPI",
        lowResolution: "Nízke rozlíšenie",
        current: "Aktuálne",
        keepTitle: "Ponechať toto rozlíšenie?",
        keepFormat: "O %d s sa samo vráti späť.",
        keep: "Ponechať",
        revert: "Vrátiť",
        noModes: "Tento displej neponúka iné rozlíšenie."
    )

    static let de = DisplayResolutionStrings(
        title: "Bildschirmauflösung",
        hubDescription: "Wähle jede Auflösung, die dein Display unterstützt, auch die HiDPI-Modi, die die Systemeinstellungen ausblenden.",
        showAll: "Alle Auflösungen zeigen",
        showAllCaption: "Mit den HiDPI- und Modi mit niedriger Auflösung, die die Systemeinstellungen ausblenden.",
        hidpi: "HiDPI",
        lowResolution: "Niedrige Auflösung",
        current: "Aktuell",
        keepTitle: "Diese Auflösung behalten?",
        keepFormat: "Sie wird in %d s von selbst zurückgesetzt.",
        keep: "Behalten",
        revert: "Zurück",
        noModes: "Dieses Display bietet keine andere Auflösung."
    )

    static let fr = DisplayResolutionStrings(
        title: "Résolution de l’écran",
        hubDescription: "Choisissez n’importe quelle résolution prise en charge par votre écran, y compris les modes HiDPI que Réglages Système masque.",
        showAll: "Afficher toutes les résolutions",
        showAllCaption: "Inclut les modes HiDPI et basse résolution que Réglages Système masque.",
        hidpi: "HiDPI",
        lowResolution: "Basse résolution",
        current: "Actuelle",
        keepTitle: "Garder cette résolution\u{00A0}?",
        keepFormat: "Elle revient d’elle-même dans %d s.",
        keep: "Garder",
        revert: "Revenir",
        noModes: "Cet écran ne propose aucune autre résolution."
    )

    static let it = DisplayResolutionStrings(
        title: "Risoluzione dello schermo",
        hubDescription: "Scegli qualsiasi risoluzione supportata dal display, compresi i modi HiDPI che Impostazioni di Sistema nasconde.",
        showAll: "Mostra tutte le risoluzioni",
        showAllCaption: "Include i modi HiDPI e a bassa risoluzione che Impostazioni di Sistema nasconde.",
        hidpi: "HiDPI",
        lowResolution: "Bassa risoluzione",
        current: "Attuale",
        keepTitle: "Mantenere questa risoluzione?",
        keepFormat: "Torna indietro da sola tra %d s.",
        keep: "Mantieni",
        revert: "Torna indietro",
        noModes: "Questo display non offre altre risoluzioni."
    )

    static let ja = DisplayResolutionStrings(
        title: "画面解像度",
        hubDescription: "システム設定で隠れている HiDPI モードを含め、ディスプレイが対応する解像度を選べます。",
        showAll: "すべての解像度を表示",
        showAllCaption: "システム設定で隠れている HiDPI と低解像度のモードも表示します。",
        hidpi: "HiDPI",
        lowResolution: "低解像度",
        current: "現在",
        keepTitle: "この解像度のままにしますか？",
        keepFormat: "%d 秒後に自動で元に戻ります。",
        keep: "このままにする",
        revert: "元に戻す",
        noModes: "このディスプレイには他の解像度がありません。"
    )

    static let ko = DisplayResolutionStrings(
        title: "화면 해상도",
        hubDescription: "시스템 설정에서 숨긴 HiDPI 모드를 포함해 디스플레이가 지원하는 모든 해상도를 고를 수 있습니다.",
        showAll: "모든 해상도 보기",
        showAllCaption: "시스템 설정에서 숨긴 HiDPI 및 저해상도 모드도 포함합니다.",
        hidpi: "HiDPI",
        lowResolution: "저해상도",
        current: "현재",
        keepTitle: "이 해상도를 유지할까요?",
        keepFormat: "%d초 후 자동으로 되돌아갑니다.",
        keep: "유지",
        revert: "되돌리기",
        noModes: "이 디스플레이는 다른 해상도를 제공하지 않습니다."
    )

    static let uk = DisplayResolutionStrings(
        title: "Роздільність екрана",
        hubDescription: "Обирайте будь-яку роздільність, яку підтримує дисплей, зокрема режими HiDPI, приховані в Системних параметрах.",
        showAll: "Показувати всі роздільності",
        showAllCaption: "Зокрема режими HiDPI та низької роздільності, приховані в Системних параметрах.",
        hidpi: "HiDPI",
        lowResolution: "Низька роздільність",
        current: "Поточна",
        keepTitle: "Залишити цю роздільність?",
        keepFormat: "Вона повернеться сама за %d с.",
        keep: "Залишити",
        revert: "Повернути",
        noModes: "Цей дисплей не пропонує іншої роздільності."
    )

    static let zhHans = DisplayResolutionStrings(
        title: "屏幕分辨率",
        hubDescription: "选择显示器支持的任意分辨率，包括系统设置隐藏的 HiDPI 模式。",
        showAll: "显示全部分辨率",
        showAllCaption: "包括系统设置隐藏的 HiDPI 和低分辨率模式。",
        hidpi: "HiDPI",
        lowResolution: "低分辨率",
        current: "当前",
        keepTitle: "保留此分辨率？",
        keepFormat: "%d 秒后将自动恢复。",
        keep: "保留",
        revert: "恢复",
        noModes: "此显示器没有其他分辨率。"
    )

    static let zhTW = DisplayResolutionStrings(
        title: "螢幕解析度",
        hubDescription: "選擇顯示器支援的任何解析度，包括系統設定隱藏的 HiDPI 模式。",
        showAll: "顯示所有解析度",
        showAllCaption: "包括系統設定隱藏的 HiDPI 和低解析度模式。",
        hidpi: "HiDPI",
        lowResolution: "低解析度",
        current: "目前",
        keepTitle: "保留此解析度？",
        keepFormat: "%d 秒後將自動還原。",
        keep: "保留",
        revert: "還原",
        noModes: "此顯示器沒有其他解析度。"
    )

    static let zhHK = zhTW
}
