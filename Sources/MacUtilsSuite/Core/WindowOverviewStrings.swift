// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// The window grid: every open window in equal tiles, grouped by app, opened from a shortcut or the panel.
struct WindowOverviewStrings {
    let title: String
    let hubDescription: String
    let panelCaption: String
    let open: String
    let caption: String
    let groupByApp: String
    let allDisplays: String
    let hint: String
    let empty: String
    let needsAccessibility: String

    static func localized(_ language: AppLanguage) -> WindowOverviewStrings {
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

    static let enUS = WindowOverviewStrings(
        title: "Window Grid",
        hubDescription: "Shows every open window in equal squares, grouped by app. Click one to go straight to it.",
        panelCaption: "Every window in equal squares",
        open: "Open window grid",
        caption: "Like Mission Control, but tidy: every window the same size and nothing on top of anything.",
        groupByApp: "Group by app",
        allDisplays: "Include windows on every display",
        hint: "Click to open · Arrow keys to choose · Esc to close",
        empty: "No open windows on this desktop.",
        needsAccessibility: "To see your windows, allow MacUtils Suite in Accessibility."
    )

    static let ptBR = WindowOverviewStrings(
        title: "Visão em grade",
        hubDescription: "Mostra todas as janelas abertas em quadrados iguais, separadas por app. Clique em uma para ir direto até ela.",
        panelCaption: "Todas as janelas em quadrados iguais",
        open: "Abrir visão em grade",
        caption: "Igual ao Mission Control, só que arrumado: toda janela do mesmo tamanho e nada por cima de nada.",
        groupByApp: "Separar por app",
        allDisplays: "Incluir janelas de todas as telas",
        hint: "Clique para abrir · Setas para escolher · Esc para fechar",
        empty: "Nenhuma janela aberta nesta mesa.",
        needsAccessibility: "Para ver suas janelas, permita o MacUtils Suite em Acessibilidade."
    )

    static let tr = WindowOverviewStrings(
        title: "Pencere Izgarası",
        hubDescription: "Açık tüm pencereleri uygulamaya göre gruplanmış eşit karelerde gösterir. Doğrudan gitmek için birine tıklayın.",
        panelCaption: "Tüm pencereler eşit karelerde",
        open: "Pencere ızgarasını aç",
        caption: "Mission Control gibi, ama düzenli: her pencere aynı boyutta ve hiçbir şey üst üste değil.",
        groupByApp: "Uygulamaya göre grupla",
        allDisplays: "Tüm ekranlardaki pencereleri dahil et",
        hint: "Açmak için tıklayın · Seçmek için oklar · Kapatmak için Esc",
        empty: "Bu masaüstünde açık pencere yok.",
        needsAccessibility: "Pencerelerinizi görmek için Erişilebilirlik’te MacUtils Suite’e izin verin."
    )

    static let ru = WindowOverviewStrings(
        title: "Сетка окон",
        hubDescription: "Показывает все открытые окна одинаковыми квадратами, сгруппированными по приложениям. Нажмите на окно, чтобы сразу перейти к нему.",
        panelCaption: "Все окна одинаковыми квадратами",
        open: "Открыть сетку окон",
        caption: "Как Mission Control, только аккуратно: все окна одного размера и ничего не перекрывается.",
        groupByApp: "Группировать по приложениям",
        allDisplays: "Окна со всех дисплеев",
        hint: "Нажмите, чтобы открыть · Стрелки для выбора · Esc для закрытия",
        empty: "На этом рабочем столе нет открытых окон.",
        needsAccessibility: "Чтобы видеть окна, разрешите MacUtils Suite в разделе «Универсальный доступ»."
    )

    static let es = WindowOverviewStrings(
        title: "Cuadrícula de ventanas",
        hubDescription: "Muestra todas las ventanas abiertas en cuadros iguales, agrupadas por app. Haz clic en una para ir directo a ella.",
        panelCaption: "Todas las ventanas en cuadros iguales",
        open: "Abrir cuadrícula de ventanas",
        caption: "Como Mission Control, pero ordenado: todas las ventanas del mismo tamaño y nada encima de nada.",
        groupByApp: "Agrupar por app",
        allDisplays: "Incluir ventanas de todas las pantallas",
        hint: "Clic para abrir · Flechas para elegir · Esc para cerrar",
        empty: "No hay ventanas abiertas en este escritorio.",
        needsAccessibility: "Para ver tus ventanas, permite MacUtils Suite en Accesibilidad."
    )

    static let sk = WindowOverviewStrings(
        title: "Mriežka okien",
        hubDescription: "Zobrazí všetky otvorené okná v rovnakých štvorcoch, zoskupené podľa aplikácie. Kliknutím prejdete priamo na okno.",
        panelCaption: "Všetky okná v rovnakých štvorcoch",
        open: "Otvoriť mriežku okien",
        caption: "Ako Mission Control, ale prehľadne: každé okno rovnako veľké a nič sa neprekrýva.",
        groupByApp: "Zoskupiť podľa aplikácie",
        allDisplays: "Zahrnúť okná zo všetkých displejov",
        hint: "Kliknutím otvoríte · Šípkami vyberiete · Esc zatvorí",
        empty: "Na tejto ploche nie sú otvorené žiadne okná.",
        needsAccessibility: "Ak chcete vidieť okná, povoľte MacUtils Suite v časti Prístupnosť."
    )

    static let de = WindowOverviewStrings(
        title: "Fensterraster",
        hubDescription: "Zeigt alle offenen Fenster in gleich großen Kacheln, nach App gruppiert. Klicke auf eines, um direkt dorthin zu wechseln.",
        panelCaption: "Alle Fenster in gleich großen Kacheln",
        open: "Fensterraster öffnen",
        caption: "Wie Mission Control, nur aufgeräumt: jedes Fenster gleich groß und nichts liegt übereinander.",
        groupByApp: "Nach App gruppieren",
        allDisplays: "Fenster aller Bildschirme einbeziehen",
        hint: "Klicken zum Öffnen · Pfeiltasten zum Wählen · Esc zum Schließen",
        empty: "Auf diesem Schreibtisch sind keine Fenster offen.",
        needsAccessibility: "Erlaube MacUtils Suite unter Bedienungshilfen, um deine Fenster zu sehen."
    )

    static let fr = WindowOverviewStrings(
        title: "Grille des fenêtres",
        hubDescription: "Affiche toutes les fenêtres ouvertes en carrés égaux, regroupées par app. Cliquez sur l’une d’elles pour y aller directement.",
        panelCaption: "Toutes les fenêtres en carrés égaux",
        open: "Ouvrir la grille des fenêtres",
        caption: "Comme Mission Control, mais rangé\u{00A0}: toutes les fenêtres de la même taille et rien les unes sur les autres.",
        groupByApp: "Regrouper par app",
        allDisplays: "Inclure les fenêtres de tous les écrans",
        hint: "Cliquez pour ouvrir · Flèches pour choisir · Échap pour fermer",
        empty: "Aucune fenêtre ouverte sur ce bureau.",
        needsAccessibility: "Pour voir vos fenêtres, autorisez MacUtils Suite dans Accessibilité."
    )

    static let it = WindowOverviewStrings(
        title: "Griglia finestre",
        hubDescription: "Mostra tutte le finestre aperte in riquadri uguali, raggruppate per app. Fai clic su una per andarci subito.",
        panelCaption: "Tutte le finestre in riquadri uguali",
        open: "Apri griglia finestre",
        caption: "Come Mission Control, ma in ordine: ogni finestra della stessa misura e niente sovrapposto.",
        groupByApp: "Raggruppa per app",
        allDisplays: "Includi le finestre di tutti gli schermi",
        hint: "Clic per aprire · Frecce per scegliere · Esc per chiudere",
        empty: "Nessuna finestra aperta su questa scrivania.",
        needsAccessibility: "Per vedere le finestre, consenti MacUtils Suite in Accessibilità."
    )

    static let ja = WindowOverviewStrings(
        title: "ウインドウグリッド",
        hubDescription: "開いているすべてのウインドウを、アプリごとに同じ大きさのタイルで表示します。クリックするとそのウインドウに移動します。",
        panelCaption: "すべてのウインドウを同じ大きさで",
        open: "ウインドウグリッドを開く",
        caption: "Mission Controlに似ていますが、整然としています。すべてのウインドウが同じ大きさで、重なりません。",
        groupByApp: "アプリごとにまとめる",
        allDisplays: "すべてのディスプレイのウインドウを含める",
        hint: "クリックで開く · 矢印キーで選択 · Escで閉じる",
        empty: "このデスクトップに開いているウインドウはありません。",
        needsAccessibility: "ウインドウを表示するには、アクセシビリティでMacUtils Suiteを許可してください。"
    )

    static let ko = WindowOverviewStrings(
        title: "윈도우 격자",
        hubDescription: "열린 모든 윈도우를 앱별로 같은 크기의 칸에 보여 줍니다. 하나를 클릭하면 바로 그 윈도우로 이동합니다.",
        panelCaption: "모든 윈도우를 같은 크기로",
        open: "윈도우 격자 열기",
        caption: "Mission Control과 비슷하지만 깔끔합니다. 모든 윈도우가 같은 크기이고 겹치지 않습니다.",
        groupByApp: "앱별로 묶기",
        allDisplays: "모든 디스플레이의 윈도우 포함",
        hint: "클릭하여 열기 · 화살표로 선택 · Esc로 닫기",
        empty: "이 데스크탑에 열린 윈도우가 없습니다.",
        needsAccessibility: "윈도우를 보려면 손쉬운 사용에서 MacUtils Suite를 허용하세요."
    )

    static let uk = WindowOverviewStrings(
        title: "Сітка вікон",
        hubDescription: "Показує всі відкриті вікна однаковими квадратами, згрупованими за програмами. Натисніть на вікно, щоб одразу перейти до нього.",
        panelCaption: "Усі вікна однаковими квадратами",
        open: "Відкрити сітку вікон",
        caption: "Як Mission Control, тільки охайно: усі вікна однакового розміру й нічого не перекривається.",
        groupByApp: "Групувати за програмами",
        allDisplays: "Вікна з усіх дисплеїв",
        hint: "Натисніть, щоб відкрити · Стрілки для вибору · Esc для закриття",
        empty: "На цьому робочому столі немає відкритих вікон.",
        needsAccessibility: "Щоб бачити вікна, дозвольте MacUtils Suite у розділі «Доступність»."
    )

    static let zhHans = WindowOverviewStrings(
        title: "窗口网格",
        hubDescription: "按 App 分组，以相同大小的方块显示所有打开的窗口。点按任一窗口即可直接前往。",
        panelCaption: "所有窗口大小一致",
        open: "打开窗口网格",
        caption: "类似调度中心，但更整齐：每个窗口大小相同，互不遮挡。",
        groupByApp: "按 App 分组",
        allDisplays: "包括所有显示器上的窗口",
        hint: "点按打开 · 方向键选择 · Esc 关闭",
        empty: "此桌面上没有打开的窗口。",
        needsAccessibility: "要查看窗口，请在“辅助功能”中允许 MacUtils Suite。"
    )

    static let zhTW = WindowOverviewStrings(
        title: "視窗網格",
        hubDescription: "依 App 分組，以相同大小的方塊顯示所有開啟的視窗。按一下任一視窗即可直接前往。",
        panelCaption: "所有視窗大小一致",
        open: "打開視窗網格",
        caption: "類似「指揮中心」，但更整齊：每個視窗大小相同，互不重疊。",
        groupByApp: "依 App 分組",
        allDisplays: "包含所有顯示器上的視窗",
        hint: "按一下打開 · 方向鍵選擇 · Esc 關閉",
        empty: "此桌面上沒有開啟的視窗。",
        needsAccessibility: "若要查看視窗，請在「輔助使用」中允許 MacUtils Suite。"
    )

    static let zhHK = zhTW
}
