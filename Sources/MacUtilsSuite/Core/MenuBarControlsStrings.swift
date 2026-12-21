// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// Menu bar controls: one icon per control, next to the clock.
struct MenuBarControlsStrings {
    let title: String
    let hubDescription: String
    let intro: String
    let keepAwake: String
    let mic: String
    let nightShift: String
    let volume: String
    let brightness: String
    let quickToggles: String
    let toggleCaption: String
    let popoverCaption: String
    let needsFeatureFormat: String
    let rightClick: String

    static func localized(_ language: AppLanguage) -> MenuBarControlsStrings {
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

    static let enUS = MenuBarControlsStrings(
        title: "Menu bar controls",
        hubDescription: "Put Keep awake, the microphone, Night Shift, volume, brightness and quick toggles in the menu bar, each with its own icon.",
        intro: "Each control you turn on gets its own icon in the menu bar. Drag with ⌘ to place it.",
        keepAwake: "Keep awake",
        mic: "Microphone",
        nightShift: "Night Shift",
        volume: "Volume and mixer",
        brightness: "Brightness",
        quickToggles: "Quick toggles",
        toggleCaption: "A click switches it on or off.",
        popoverCaption: "A click opens its controls.",
        needsFeatureFormat: "Install “%@” in Features to use it.",
        rightClick: "Right-click any of them for Settings."
    )

    static let ptBR = MenuBarControlsStrings(
        title: "Controles na barra de menus",
        hubDescription: "Coloque Manter acordado, o microfone, Night Shift, volume, brilho e atalhos rápidos na barra de menus, cada um com seu ícone.",
        intro: "Cada controle que você liga ganha seu próprio ícone na barra de menus. Arraste com ⌘ para posicionar.",
        keepAwake: "Manter acordado",
        mic: "Microfone",
        nightShift: "Night Shift",
        volume: "Volume e mixer",
        brightness: "Brilho",
        quickToggles: "Atalhos rápidos",
        toggleCaption: "Um clique liga ou desliga.",
        popoverCaption: "Um clique abre os controles.",
        needsFeatureFormat: "Instale “%@” em Recursos para usar.",
        rightClick: "Clique com o botão direito em qualquer um para abrir os Ajustes."
    )

    static let tr = MenuBarControlsStrings(
        title: "Menü çubuğu denetimleri",
        hubDescription: "Uyanık tut, mikrofon, Night Shift, ses, parlaklık ve hızlı geçişleri menü çubuğuna kendi simgeleriyle koyun.",
        intro: "Açtığınız her denetim menü çubuğunda kendi simgesini alır. Yerleştirmek için ⌘ ile sürükleyin.",
        keepAwake: "Uyanık tut",
        mic: "Mikrofon",
        nightShift: "Night Shift",
        volume: "Ses ve karıştırıcı",
        brightness: "Parlaklık",
        quickToggles: "Hızlı geçişler",
        toggleCaption: "Bir tık açar veya kapatır.",
        popoverCaption: "Bir tık denetimlerini açar.",
        needsFeatureFormat: "Kullanmak için Özellikler’den “%@” yükleyin.",
        rightClick: "Ayarlar için herhangi birine sağ tıklayın."
    )

    static let ru = MenuBarControlsStrings(
        title: "Элементы в строке меню",
        hubDescription: "Поместите «Не спать», микрофон, Night Shift, громкость, яркость и быстрые переключатели в строку меню, каждый со своим значком.",
        intro: "Каждый включённый элемент получает свой значок в строке меню. Перетащите с ⌘, чтобы расставить.",
        keepAwake: "Не спать",
        mic: "Микрофон",
        nightShift: "Night Shift",
        volume: "Громкость и микшер",
        brightness: "Яркость",
        quickToggles: "Быстрые переключатели",
        toggleCaption: "Щелчок включает или выключает.",
        popoverCaption: "Щелчок открывает настройки элемента.",
        needsFeatureFormat: "Установите «%@» в разделе «Функции».",
        rightClick: "Щёлкните любой правой кнопкой, чтобы открыть Настройки."
    )

    static let es = MenuBarControlsStrings(
        title: "Controles en la barra de menús",
        hubDescription: "Pon Mantener despierto, el micrófono, Night Shift, volumen, brillo y accesos rápidos en la barra de menús, cada uno con su icono.",
        intro: "Cada control que actives tiene su propio icono en la barra de menús. Arrástralo con ⌘ para colocarlo.",
        keepAwake: "Mantener despierto",
        mic: "Micrófono",
        nightShift: "Night Shift",
        volume: "Volumen y mezclador",
        brightness: "Brillo",
        quickToggles: "Accesos rápidos",
        toggleCaption: "Un clic lo activa o desactiva.",
        popoverCaption: "Un clic abre sus controles.",
        needsFeatureFormat: "Instala “%@” en Funciones para usarlo.",
        rightClick: "Haz clic derecho en cualquiera para abrir Ajustes."
    )

    static let sk = MenuBarControlsStrings(
        title: "Ovládače na lište menu",
        hubDescription: "Dajte Nechať zapnutý, mikrofón, Night Shift, hlasitosť, jas a rýchle prepínače na lištu menu, každý s vlastnou ikonou.",
        intro: "Každý zapnutý ovládač dostane vlastnú ikonu na lište menu. Umiestnite ho ťahaním s ⌘.",
        keepAwake: "Nechať zapnutý",
        mic: "Mikrofón",
        nightShift: "Night Shift",
        volume: "Hlasitosť a mixér",
        brightness: "Jas",
        quickToggles: "Rýchle prepínače",
        toggleCaption: "Kliknutie zapne alebo vypne.",
        popoverCaption: "Kliknutie otvorí ovládanie.",
        needsFeatureFormat: "Na použitie nainštalujte „%@“ vo Funkciách.",
        rightClick: "Kliknutím pravým tlačidlom otvoríte Nastavenia."
    )

    static let de = MenuBarControlsStrings(
        title: "Steuerungen in der Menüleiste",
        hubDescription: "Leg Wach halten, das Mikrofon, Night Shift, Lautstärke, Helligkeit und Schnellschalter in die Menüleiste, jeweils mit eigenem Symbol.",
        intro: "Jede eingeschaltete Steuerung bekommt ein eigenes Symbol in der Menüleiste. Mit ⌘ ziehen, um sie zu platzieren.",
        keepAwake: "Wach halten",
        mic: "Mikrofon",
        nightShift: "Night Shift",
        volume: "Lautstärke und Mixer",
        brightness: "Helligkeit",
        quickToggles: "Schnellschalter",
        toggleCaption: "Ein Klick schaltet ein oder aus.",
        popoverCaption: "Ein Klick öffnet die Steuerung.",
        needsFeatureFormat: "Installiere „%@“ unter Funktionen, um sie zu nutzen.",
        rightClick: "Rechtsklick auf eine öffnet die Einstellungen."
    )

    static let fr = MenuBarControlsStrings(
        title: "Commandes dans la barre des menus",
        hubDescription: "Placez Rester éveillé, le micro, Night Shift, le volume, la luminosité et les raccourcis rapides dans la barre des menus, chacun avec son icône.",
        intro: "Chaque commande activée a sa propre icône dans la barre des menus. Faites-la glisser avec ⌘ pour la placer.",
        keepAwake: "Rester éveillé",
        mic: "Micro",
        nightShift: "Night Shift",
        volume: "Volume et mixeur",
        brightness: "Luminosité",
        quickToggles: "Raccourcis rapides",
        toggleCaption: "Un clic l’active ou la désactive.",
        popoverCaption: "Un clic ouvre ses réglages.",
        needsFeatureFormat: "Installez «\u{00A0}%@\u{00A0}» dans Fonctions pour l’utiliser.",
        rightClick: "Clic droit sur l’une d’elles pour ouvrir les Réglages."
    )

    static let it = MenuBarControlsStrings(
        title: "Controlli nella barra dei menu",
        hubDescription: "Metti Mantieni attivo, il microfono, Night Shift, volume, luminosità e scorciatoie rapide nella barra dei menu, ognuno con la sua icona.",
        intro: "Ogni controllo attivato ha la sua icona nella barra dei menu. Trascinalo con ⌘ per posizionarlo.",
        keepAwake: "Mantieni attivo",
        mic: "Microfono",
        nightShift: "Night Shift",
        volume: "Volume e mixer",
        brightness: "Luminosità",
        quickToggles: "Scorciatoie rapide",
        toggleCaption: "Un clic lo attiva o disattiva.",
        popoverCaption: "Un clic apre i suoi controlli.",
        needsFeatureFormat: "Installa “%@” in Funzioni per usarlo.",
        rightClick: "Fai clic destro su uno qualsiasi per aprire le Impostazioni."
    )

    static let ja = MenuBarControlsStrings(
        title: "メニューバーのコントロール",
        hubDescription: "スリープ防止、マイク、Night Shift、音量、明るさ、クイック切り替えを、それぞれ専用のアイコンでメニューバーに置けます。",
        intro: "オンにしたコントロールごとにメニューバーにアイコンが付きます。⌘ を押しながらドラッグして配置できます。",
        keepAwake: "スリープ防止",
        mic: "マイク",
        nightShift: "Night Shift",
        volume: "音量とミキサー",
        brightness: "明るさ",
        quickToggles: "クイック切り替え",
        toggleCaption: "クリックでオン／オフします。",
        popoverCaption: "クリックでコントロールを開きます。",
        needsFeatureFormat: "使うには「機能」で「%@」をインストールしてください。",
        rightClick: "右クリックで設定を開きます。"
    )

    static let ko = MenuBarControlsStrings(
        title: "메뉴 막대 컨트롤",
        hubDescription: "깨어 있기, 마이크, Night Shift, 음량, 밝기, 빠른 전환을 각각의 아이콘으로 메뉴 막대에 둡니다.",
        intro: "켠 컨트롤마다 메뉴 막대에 아이콘이 생깁니다. ⌘를 누른 채 드래그해 배치하세요.",
        keepAwake: "깨어 있기",
        mic: "마이크",
        nightShift: "Night Shift",
        volume: "음량 및 믹서",
        brightness: "밝기",
        quickToggles: "빠른 전환",
        toggleCaption: "클릭하면 켜거나 끕니다.",
        popoverCaption: "클릭하면 컨트롤이 열립니다.",
        needsFeatureFormat: "사용하려면 기능에서 ‘%@’을(를) 설치하세요.",
        rightClick: "아무 아이콘이나 오른쪽 클릭하면 설정이 열립니다."
    )

    static let uk = MenuBarControlsStrings(
        title: "Елементи в рядку меню",
        hubDescription: "Розмістіть «Не спати», мікрофон, Night Shift, гучність, яскравість і швидкі перемикачі в рядку меню, кожен зі своєю іконкою.",
        intro: "Кожен увімкнений елемент отримує свою іконку в рядку меню. Перетягніть з ⌘, щоб розставити.",
        keepAwake: "Не спати",
        mic: "Мікрофон",
        nightShift: "Night Shift",
        volume: "Гучність і мікшер",
        brightness: "Яскравість",
        quickToggles: "Швидкі перемикачі",
        toggleCaption: "Клік вмикає або вимикає.",
        popoverCaption: "Клік відкриває його керування.",
        needsFeatureFormat: "Установіть «%@» у розділі «Функції».",
        rightClick: "Клацніть будь-який правою кнопкою, щоб відкрити Параметри."
    )

    static let zhHans = MenuBarControlsStrings(
        title: "菜单栏控制",
        hubDescription: "把保持唤醒、麦克风、夜览、音量、亮度和快捷开关放进菜单栏，每个都有自己的图标。",
        intro: "你打开的每个控制都会在菜单栏有自己的图标。按住 ⌘ 拖移来摆放。",
        keepAwake: "保持唤醒",
        mic: "麦克风",
        nightShift: "夜览",
        volume: "音量和混音器",
        brightness: "亮度",
        quickToggles: "快捷开关",
        toggleCaption: "点按即可打开或关闭。",
        popoverCaption: "点按会打开它的控制。",
        needsFeatureFormat: "请在“功能”中安装“%@”后使用。",
        rightClick: "右键点按任意一个可打开设置。"
    )

    static let zhTW = MenuBarControlsStrings(
        title: "選單列控制",
        hubDescription: "把保持喚醒、麥克風、夜覽、音量、亮度和快速開關放進選單列，每個都有自己的圖像。",
        intro: "你開啟的每個控制都會在選單列有自己的圖像。按住 ⌘ 拖移來擺放。",
        keepAwake: "保持喚醒",
        mic: "麥克風",
        nightShift: "夜覽",
        volume: "音量和混音器",
        brightness: "亮度",
        quickToggles: "快速開關",
        toggleCaption: "按一下即可開啟或關閉。",
        popoverCaption: "按一下會打開它的控制。",
        needsFeatureFormat: "請在「功能」中安裝「%@」後使用。",
        rightClick: "按右鍵點任一個可打開設定。"
    )

    static let zhHK = zhTW
}
