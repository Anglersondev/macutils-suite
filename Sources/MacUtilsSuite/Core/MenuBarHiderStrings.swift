// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// Hide menu bar icons: an arrow and a divider that tuck icons away.
struct MenuBarHiderStrings {
    let title: String
    let hubDescription: String
    let enable: String
    let howTo: String
    let autoHide: String
    let delay: String
    let secondsFormat: String
    let startHidden: String
    let wrongOrder: String
    let showNow: String
    let hideNow: String
    let nativeNote: String

    static func localized(_ language: AppLanguage) -> MenuBarHiderStrings {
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

    static let enUS = MenuBarHiderStrings(
        title: "Hide menu bar icons",
        hubDescription: "Tuck the menu bar icons you rarely use behind an arrow",
        enable: "Hide icons behind the arrow",
        howTo: "Hold ⌘ and drag the icons you want to hide to the left of the | divider. Click the arrow to show or hide them.",
        autoHide: "Hide again after a few seconds",
        delay: "Hide after",
        secondsFormat: "%d s",
        startHidden: "Start with the icons hidden",
        wrongOrder: "Put the | divider to the left of the arrow first: hold ⌘ and drag it.",
        showNow: "Show icons",
        hideNow: "Hide icons",
        nativeNote: "macOS can also turn single icons off in System Settings › Menu Bar."
    )

    static let ptBR = MenuBarHiderStrings(
        title: "Esconder ícones da barra de menus",
        hubDescription: "Guarda atrás de uma setinha os ícones da barra que você pouco usa",
        enable: "Esconder ícones atrás da setinha",
        howTo: "Segure ⌘ e arraste os ícones que quer esconder para a esquerda da divisória |. Clique na setinha para mostrar ou esconder.",
        autoHide: "Esconder de novo depois de alguns segundos",
        delay: "Esconder depois de",
        secondsFormat: "%d s",
        startHidden: "Começar com os ícones escondidos",
        wrongOrder: "Coloque antes a divisória | à esquerda da setinha: segure ⌘ e arraste.",
        showNow: "Mostrar ícones",
        hideNow: "Esconder ícones",
        nativeNote: "O macOS também desliga ícones um a um em Ajustes do Sistema › Barra de Menus."
    )

    static let tr = MenuBarHiderStrings(
        title: "Menü çubuğu simgelerini gizle",
        hubDescription: "Az kullandığınız menü çubuğu simgelerini bir okun arkasına saklayın",
        enable: "Simgeleri okun arkasına gizle",
        howTo: "⌘ tuşunu basılı tutup gizlemek istediğiniz simgeleri | ayırıcısının soluna sürükleyin. Göstermek ya da gizlemek için oka tıklayın.",
        autoHide: "Birkaç saniye sonra yeniden gizle",
        delay: "Gizleme süresi",
        secondsFormat: "%d sn",
        startHidden: "Simgeler gizli başlasın",
        wrongOrder: "Önce | ayırıcısını okun soluna koyun: ⌘ tuşunu basılı tutup sürükleyin.",
        showNow: "Simgeleri göster",
        hideNow: "Simgeleri gizle",
        nativeNote: "macOS tek tek simgeleri Sistem Ayarları › Menü Çubuğu’nda da kapatabilir."
    )

    static let ru = MenuBarHiderStrings(
        title: "Скрытие значков в строке меню",
        hubDescription: "Прячьте редко используемые значки строки меню за стрелкой",
        enable: "Прятать значки за стрелкой",
        howTo: "Удерживая ⌘, перетащите значки, которые нужно скрыть, левее разделителя |. Нажмите стрелку, чтобы показать или скрыть их.",
        autoHide: "Снова скрывать через несколько секунд",
        delay: "Скрывать через",
        secondsFormat: "%d с",
        startHidden: "Начинать со скрытыми значками",
        wrongOrder: "Сначала поставьте разделитель | левее стрелки: удерживайте ⌘ и перетащите его.",
        showNow: "Показать значки",
        hideNow: "Скрыть значки",
        nativeNote: "macOS также может отключать отдельные значки в Системных настройках › Строка меню."
    )

    static let es = MenuBarHiderStrings(
        title: "Ocultar iconos de la barra de menús",
        hubDescription: "Guarda tras una flecha los iconos de la barra que usas poco",
        enable: "Ocultar iconos tras la flecha",
        howTo: "Mantén ⌘ y arrastra los iconos que quieras ocultar a la izquierda del divisor |. Haz clic en la flecha para mostrarlos u ocultarlos.",
        autoHide: "Volver a ocultar tras unos segundos",
        delay: "Ocultar tras",
        secondsFormat: "%d s",
        startHidden: "Empezar con los iconos ocultos",
        wrongOrder: "Pon antes el divisor | a la izquierda de la flecha: mantén ⌘ y arrástralo.",
        showNow: "Mostrar iconos",
        hideNow: "Ocultar iconos",
        nativeNote: "macOS también puede desactivar iconos uno a uno en Ajustes del Sistema › Barra de menús."
    )

    static let sk = MenuBarHiderStrings(
        title: "Skryť ikony v lište menu",
        hubDescription: "Schovajte málo používané ikony lišty menu za šípku",
        enable: "Skryť ikony za šípku",
        howTo: "Podržte ⌘ a presuňte ikony, ktoré chcete skryť, naľavo od oddeľovača |. Kliknutím na šípku ich zobrazíte alebo skryjete.",
        autoHide: "Znova skryť po pár sekundách",
        delay: "Skryť po",
        secondsFormat: "%d s",
        startHidden: "Začať so skrytými ikonami",
        wrongOrder: "Najprv dajte oddeľovač | naľavo od šípky: podržte ⌘ a presuňte ho.",
        showNow: "Zobraziť ikony",
        hideNow: "Skryť ikony",
        nativeNote: "macOS vie vypnúť jednotlivé ikony aj v Systémových nastaveniach › Lišta menu."
    )

    static let de = MenuBarHiderStrings(
        title: "Menüleistensymbole ausblenden",
        hubDescription: "Selten genutzte Menüleistensymbole hinter einem Pfeil verstauen",
        enable: "Symbole hinter dem Pfeil ausblenden",
        howTo: "Halte ⌘ gedrückt und ziehe die Symbole, die verschwinden sollen, links neben den Trenner |. Klicke auf den Pfeil, um sie ein- oder auszublenden.",
        autoHide: "Nach einigen Sekunden wieder ausblenden",
        delay: "Ausblenden nach",
        secondsFormat: "%d s",
        startHidden: "Mit ausgeblendeten Symbolen starten",
        wrongOrder: "Zieh zuerst den Trenner | links neben den Pfeil: ⌘ gedrückt halten und ziehen.",
        showNow: "Symbole zeigen",
        hideNow: "Symbole ausblenden",
        nativeNote: "macOS kann einzelne Symbole auch in Systemeinstellungen › Menüleiste ausschalten."
    )

    static let fr = MenuBarHiderStrings(
        title: "Masquer des icônes de la barre des menus",
        hubDescription: "Rangez derrière une flèche les icônes de la barre des menus peu utilisées",
        enable: "Masquer les icônes derrière la flèche",
        howTo: "Maintenez ⌘ et faites glisser les icônes à masquer à gauche du séparateur |. Cliquez sur la flèche pour les afficher ou les masquer.",
        autoHide: "Masquer à nouveau après quelques secondes",
        delay: "Masquer après",
        secondsFormat: "%d s",
        startHidden: "Démarrer avec les icônes masquées",
        wrongOrder: "Placez d’abord le séparateur | à gauche de la flèche\u{00A0}: maintenez ⌘ et faites-le glisser.",
        showNow: "Afficher les icônes",
        hideNow: "Masquer les icônes",
        nativeNote: "macOS peut aussi désactiver des icônes une à une dans Réglages Système › Barre des menus."
    )

    static let it = MenuBarHiderStrings(
        title: "Nascondi icone della barra dei menu",
        hubDescription: "Metti dietro una freccia le icone della barra dei menu che usi poco",
        enable: "Nascondi le icone dietro la freccia",
        howTo: "Tieni premuto ⌘ e trascina le icone da nascondere a sinistra del divisore |. Fai clic sulla freccia per mostrarle o nasconderle.",
        autoHide: "Nascondi di nuovo dopo qualche secondo",
        delay: "Nascondi dopo",
        secondsFormat: "%d s",
        startHidden: "Inizia con le icone nascoste",
        wrongOrder: "Metti prima il divisore | a sinistra della freccia: tieni premuto ⌘ e trascinalo.",
        showNow: "Mostra icone",
        hideNow: "Nascondi icone",
        nativeNote: "macOS può anche disattivare singole icone in Impostazioni di Sistema › Barra dei menu."
    )

    static let ja = MenuBarHiderStrings(
        title: "メニューバーのアイコンを隠す",
        hubDescription: "あまり使わないメニューバーのアイコンを矢印の裏にしまう",
        enable: "アイコンを矢印の裏に隠す",
        howTo: "⌘キーを押しながら、隠したいアイコンを区切り線 | の左側へドラッグします。矢印をクリックすると表示/非表示を切り替えます。",
        autoHide: "数秒後にまた隠す",
        delay: "隠すまで",
        secondsFormat: "%d秒",
        startHidden: "アイコンを隠した状態で開始",
        wrongOrder: "先に区切り線 | を矢印の左側に置いてください: ⌘キーを押しながらドラッグします。",
        showNow: "アイコンを表示",
        hideNow: "アイコンを隠す",
        nativeNote: "macOSの「システム設定」›「メニューバー」でも個別のアイコンをオフにできます。"
    )

    static let ko = MenuBarHiderStrings(
        title: "메뉴 막대 아이콘 숨기기",
        hubDescription: "잘 쓰지 않는 메뉴 막대 아이콘을 화살표 뒤로 숨기기",
        enable: "화살표 뒤로 아이콘 숨기기",
        howTo: "⌘를 누른 채 숨길 아이콘을 구분선 | 왼쪽으로 드래그하세요. 화살표를 클릭하면 보이거나 숨겨집니다.",
        autoHide: "몇 초 후 다시 숨기기",
        delay: "숨기기까지",
        secondsFormat: "%d초",
        startHidden: "아이콘을 숨긴 채로 시작",
        wrongOrder: "먼저 구분선 |을 화살표 왼쪽에 두세요: ⌘를 누른 채 드래그합니다.",
        showNow: "아이콘 보기",
        hideNow: "아이콘 숨기기",
        nativeNote: "macOS의 시스템 설정 › 메뉴 막대에서도 아이콘을 하나씩 끌 수 있습니다."
    )

    static let uk = MenuBarHiderStrings(
        title: "Приховування іконок у рядку меню",
        hubDescription: "Ховайте рідко вживані іконки рядка меню за стрілкою",
        enable: "Ховати іконки за стрілкою",
        howTo: "Утримуючи ⌘, перетягніть іконки, які треба сховати, лівіше розділювача |. Натисніть стрілку, щоб показати чи сховати їх.",
        autoHide: "Знову ховати за кілька секунд",
        delay: "Ховати через",
        secondsFormat: "%d с",
        startHidden: "Починати з прихованими іконками",
        wrongOrder: "Спершу поставте розділювач | лівіше стрілки: утримуйте ⌘ і перетягніть його.",
        showNow: "Показати іконки",
        hideNow: "Сховати іконки",
        nativeNote: "macOS також може вимикати окремі іконки в Системних параметрах › Рядок меню."
    )

    static let zhHans = MenuBarHiderStrings(
        title: "隐藏菜单栏图标",
        hubDescription: "把不常用的菜单栏图标收进一个箭头后面",
        enable: "把图标藏在箭头后面",
        howTo: "按住 ⌘ 把想隐藏的图标拖到分隔线 | 左边。点按箭头即可显示或隐藏。",
        autoHide: "几秒后再次隐藏",
        delay: "隐藏前等待",
        secondsFormat: "%d 秒",
        startHidden: "启动时隐藏图标",
        wrongOrder: "请先把分隔线 | 放到箭头左边：按住 ⌘ 拖动它。",
        showNow: "显示图标",
        hideNow: "隐藏图标",
        nativeNote: "macOS 也可以在“系统设置”›“菜单栏”中逐个关闭图标。"
    )

    static let zhTW = MenuBarHiderStrings(
        title: "隱藏選單列圖像",
        hubDescription: "把不常用的選單列圖像收進一個箭頭後面",
        enable: "把圖像藏在箭頭後面",
        howTo: "按住 ⌘ 把想隱藏的圖像拖到分隔線 | 左邊。按一下箭頭即可顯示或隱藏。",
        autoHide: "幾秒後再次隱藏",
        delay: "隱藏前等待",
        secondsFormat: "%d 秒",
        startHidden: "啟動時隱藏圖像",
        wrongOrder: "請先把分隔線 | 放到箭頭左邊：按住 ⌘ 拖移它。",
        showNow: "顯示圖像",
        hideNow: "隱藏圖像",
        nativeNote: "macOS 也可以在「系統設定」›「選單列」中逐一關閉圖像。"
    )

    static let zhHK = zhTW
}
