// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// The screen ruler: drag on the screen to measure width, height and distance.
struct ScreenRulerStrings {
    let title: String
    let hubDescription: String
    let panelCaption: String
    let open: String
    let hint: String
    let units: String
    let points: String
    let pixels: String
    let unitsCaption: String
    let copied: String

    static func localized(_ language: AppLanguage) -> ScreenRulerStrings {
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

    static let enUS = ScreenRulerStrings(
        title: "Screen Ruler",
        hubDescription: "Measure anything on screen: drag to see the width, height and distance in points or pixels.",
        panelCaption: "Measure distances on screen",
        open: "Open ruler",
        hint: "Drag to measure · ⌘C copies · Esc closes",
        units: "Unit",
        points: "Points",
        pixels: "Pixels",
        unitsCaption: "Points are the sizes macOS and apps use. Pixels are the real dots of the display, twice as many on a Retina display.",
        copied: "Measurement copied"
    )

    static let ptBR = ScreenRulerStrings(
        title: "Régua de tela",
        hubDescription: "Meça qualquer coisa na tela: arraste para ver a largura, a altura e a distância em pontos ou pixels.",
        panelCaption: "Meça distâncias na tela",
        open: "Abrir régua",
        hint: "Arraste para medir · ⌘C copia · Esc fecha",
        units: "Unidade",
        points: "Pontos",
        pixels: "Pixels",
        unitsCaption: "Pontos são as medidas que o macOS e os apps usam. Pixels são os pontinhos reais da tela, o dobro numa tela Retina.",
        copied: "Medida copiada"
    )

    static let tr = ScreenRulerStrings(
        title: "Ekran Cetveli",
        hubDescription: "Ekrandaki her şeyi ölçün: genişliği, yüksekliği ve mesafeyi nokta veya piksel olarak görmek için sürükleyin.",
        panelCaption: "Ekranda mesafe ölçün",
        open: "Cetveli aç",
        hint: "Ölçmek için sürükleyin · ⌘C kopyalar · Esc kapatır",
        units: "Birim",
        points: "Nokta",
        pixels: "Piksel",
        unitsCaption: "Noktalar macOS’un ve uygulamaların kullandığı ölçülerdir. Pikseller ekranın gerçek noktalarıdır, Retina ekranda iki katı.",
        copied: "Ölçü kopyalandı"
    )

    static let ru = ScreenRulerStrings(
        title: "Экранная линейка",
        hubDescription: "Измеряйте что угодно на экране: потяните, чтобы увидеть ширину, высоту и расстояние в пунктах или пикселях.",
        panelCaption: "Измерение расстояний на экране",
        open: "Открыть линейку",
        hint: "Потяните, чтобы измерить · ⌘C копирует · Esc закрывает",
        units: "Единица",
        points: "Пункты",
        pixels: "Пиксели",
        unitsCaption: "Пункты — это размеры, которыми пользуются macOS и приложения. Пиксели — реальные точки экрана, на Retina их вдвое больше.",
        copied: "Размер скопирован"
    )

    static let es = ScreenRulerStrings(
        title: "Regla de pantalla",
        hubDescription: "Mide lo que sea en pantalla: arrastra para ver el ancho, el alto y la distancia en puntos o píxeles.",
        panelCaption: "Mide distancias en pantalla",
        open: "Abrir regla",
        hint: "Arrastra para medir · ⌘C copia · Esc cierra",
        units: "Unidad",
        points: "Puntos",
        pixels: "Píxeles",
        unitsCaption: "Los puntos son las medidas que usan macOS y las apps. Los píxeles son los puntos reales de la pantalla, el doble en una pantalla Retina.",
        copied: "Medida copiada"
    )

    static let sk = ScreenRulerStrings(
        title: "Pravítko obrazovky",
        hubDescription: "Zmerajte čokoľvek na obrazovke: potiahnutím uvidíte šírku, výšku a vzdialenosť v bodoch alebo pixeloch.",
        panelCaption: "Merajte vzdialenosti na obrazovke",
        open: "Otvoriť pravítko",
        hint: "Potiahnutím meriate · ⌘C kopíruje · Esc zatvorí",
        units: "Jednotka",
        points: "Body",
        pixels: "Pixely",
        unitsCaption: "Body sú rozmery, ktoré používa macOS a aplikácie. Pixely sú skutočné bodky displeja, na Retina displeji dvojnásobne.",
        copied: "Rozmer skopírovaný"
    )

    static let de = ScreenRulerStrings(
        title: "Bildschirmlineal",
        hubDescription: "Miss alles auf dem Bildschirm: Ziehe, um Breite, Höhe und Abstand in Punkten oder Pixeln zu sehen.",
        panelCaption: "Abstände auf dem Bildschirm messen",
        open: "Lineal öffnen",
        hint: "Ziehen zum Messen · ⌘C kopiert · Esc schließt",
        units: "Einheit",
        points: "Punkte",
        pixels: "Pixel",
        unitsCaption: "Punkte sind die Maße, die macOS und Apps verwenden. Pixel sind die echten Bildpunkte, auf einem Retina-Display doppelt so viele.",
        copied: "Maß kopiert"
    )

    static let fr = ScreenRulerStrings(
        title: "Règle d’écran",
        hubDescription: "Mesurez tout ce qui est à l’écran\u{00A0}: faites glisser pour voir la largeur, la hauteur et la distance en points ou en pixels.",
        panelCaption: "Mesurez des distances à l’écran",
        open: "Ouvrir la règle",
        hint: "Glissez pour mesurer · ⌘C copie · Échap ferme",
        units: "Unité",
        points: "Points",
        pixels: "Pixels",
        unitsCaption: "Les points sont les mesures utilisées par macOS et les apps. Les pixels sont les vrais points de l’écran, deux fois plus nombreux sur un écran Retina.",
        copied: "Mesure copiée"
    )

    static let it = ScreenRulerStrings(
        title: "Righello schermo",
        hubDescription: "Misura qualsiasi cosa sullo schermo: trascina per vedere larghezza, altezza e distanza in punti o pixel.",
        panelCaption: "Misura le distanze sullo schermo",
        open: "Apri righello",
        hint: "Trascina per misurare · ⌘C copia · Esc chiude",
        units: "Unità",
        points: "Punti",
        pixels: "Pixel",
        unitsCaption: "I punti sono le misure usate da macOS e dalle app. I pixel sono i veri puntini dello schermo, il doppio su uno schermo Retina.",
        copied: "Misura copiata"
    )

    static let ja = ScreenRulerStrings(
        title: "スクリーン定規",
        hubDescription: "画面上の何でも測れます。ドラッグすると幅、高さ、距離をポイントまたはピクセルで表示します。",
        panelCaption: "画面上の距離を測る",
        open: "定規を開く",
        hint: "ドラッグで測定 · ⌘Cでコピー · Escで閉じる",
        units: "単位",
        points: "ポイント",
        pixels: "ピクセル",
        unitsCaption: "ポイントはmacOSとアプリが使うサイズです。ピクセルはディスプレイの実際の点で、Retinaディスプレイでは2倍になります。",
        copied: "寸法をコピーしました"
    )

    static let ko = ScreenRulerStrings(
        title: "화면 자",
        hubDescription: "화면의 무엇이든 재어 보세요. 드래그하면 너비, 높이, 거리를 포인트나 픽셀로 보여 줍니다.",
        panelCaption: "화면에서 거리 재기",
        open: "자 열기",
        hint: "드래그하여 재기 · ⌘C로 복사 · Esc로 닫기",
        units: "단위",
        points: "포인트",
        pixels: "픽셀",
        unitsCaption: "포인트는 macOS와 앱이 쓰는 크기입니다. 픽셀은 디스플레이의 실제 점으로, Retina 디스플레이에서는 두 배입니다.",
        copied: "치수를 복사했습니다"
    )

    static let uk = ScreenRulerStrings(
        title: "Екранна лінійка",
        hubDescription: "Вимірюйте будь-що на екрані: потягніть, щоб побачити ширину, висоту й відстань у пунктах або пікселях.",
        panelCaption: "Вимірювання відстаней на екрані",
        open: "Відкрити лінійку",
        hint: "Потягніть, щоб виміряти · ⌘C копіює · Esc закриває",
        units: "Одиниця",
        points: "Пункти",
        pixels: "Пікселі",
        unitsCaption: "Пункти — це розміри, якими користуються macOS і програми. Пікселі — справжні точки екрана, на Retina їх удвічі більше.",
        copied: "Розмір скопійовано"
    )

    static let zhHans = ScreenRulerStrings(
        title: "屏幕标尺",
        hubDescription: "测量屏幕上的任何东西：拖移即可查看宽度、高度和距离，单位可选点或像素。",
        panelCaption: "测量屏幕上的距离",
        open: "打开标尺",
        hint: "拖移测量 · ⌘C 拷贝 · Esc 关闭",
        units: "单位",
        points: "点",
        pixels: "像素",
        unitsCaption: "点是 macOS 和 App 使用的尺寸。像素是显示器上真实的点，在视网膜显示器上数量翻倍。",
        copied: "已拷贝尺寸"
    )

    static let zhTW = ScreenRulerStrings(
        title: "螢幕尺規",
        hubDescription: "測量螢幕上的任何東西：拖移即可查看寬度、高度和距離，單位可選點或像素。",
        panelCaption: "測量螢幕上的距離",
        open: "打開尺規",
        hint: "拖移測量 · ⌘C 拷貝 · Esc 關閉",
        units: "單位",
        points: "點",
        pixels: "像素",
        unitsCaption: "點是 macOS 和 App 使用的尺寸。像素是顯示器上真實的點，在 Retina 顯示器上數量加倍。",
        copied: "已拷貝尺寸"
    )

    static let zhHK = zhTW
}
