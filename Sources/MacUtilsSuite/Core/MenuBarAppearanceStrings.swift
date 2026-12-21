// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint
// Modifications Copyright (C) 2026 Anglerson

import Foundation

struct MenuBarAppearanceStrings {
    let label: String
    let values: String
    let bars: String
    let stackProcessors: String
    let stackTop: String
    let stackBottom: String
    let addStack: String
    let removeStack: String
    let caption: String
    let customize: String
    let normalColor: String
    let mediumColor: String
    let highColor: String
    let mediumFrom: String
    let highFrom: String
}

extension FeatureStrings {
    static func menuBarAppearance(_ language: AppLanguage) -> MenuBarAppearanceStrings {
        switch language {
        case .enUS: return .enUS
        case .nl: return .nl
        case .ptBR: return .ptBR
        case .tr: return .tr
        case .ru: return .ru
        case .es: return .es
        case .ca: return .ca
        case .sk: return .sk
        case .cs: return .cs
        case .de: return .de
        case .fr: return .fr
        case .it: return .it
        case .ja: return .ja
        case .ko: return .ko
        case .zhHans: return .zhHans
        case .zhTW: return .zhTW
        case .zhHK: return .zhHK
        case .uk: return .uk
        }
    }
}

extension MenuBarAppearanceStrings {
    static let enUS = MenuBarAppearanceStrings(
        label: "Usage display",
        values: "Values",
        bars: "Bars",
        stackProcessors: "Stack readings",
        stackTop: "Top reading",
        stackBottom: "Bottom reading",
        addStack: "Add stack",
        removeStack: "Remove stack",
        caption: "Bars apply to CPU, GPU, memory and disk usage. Other readings stay numeric.",
        customize: "Bar colors and limits",
        normalColor: "Normal color",
        mediumColor: "Medium color",
        highColor: "High color",
        mediumFrom: "Medium from",
        highFrom: "High from"
    )

    static let nl = MenuBarAppearanceStrings(
        label: "Gebruiksweergave",
        values: "Waarden",
        bars: "Balken",
        stackProcessors: "Metingen onder elkaar",
        stackTop: "Bovenste meting",
        stackBottom: "Onderste meting",
        addStack: "Voeg stapel toe",
        removeStack: "Verwijder stapel",
        caption: "Balken gelden voor CPU-, GPU-, geheugen- en schijfgebruik. Andere metingen blijven numeriek.",
        customize: "Balkkleuren en limieten",
        normalColor: "Normale kleur",
        mediumColor: "Kleur gemiddeld",
        highColor: "Kleur hoog",
        mediumFrom: "Gemiddeld vanaf",
        highFrom: "Hoog vanaf"
    )

    static let ptBR = MenuBarAppearanceStrings(
        label: "Exibição de uso",
        values: "Valores",
        bars: "Barras",
        stackProcessors: "Empilhar leituras",
        stackTop: "Leitura de cima",
        stackBottom: "Leitura de baixo",
        addStack: "Adicionar pilha",
        removeStack: "Remover pilha",
        caption: "As barras mostram o uso de CPU, GPU, memória e disco. As outras leituras continuam numéricas.",
        customize: "Cores e limites das barras",
        normalColor: "Cor normal",
        mediumColor: "Cor média",
        highColor: "Cor alta",
        mediumFrom: "Médio a partir de",
        highFrom: "Alto a partir de"
    )

    static let tr = MenuBarAppearanceStrings(
        label: "Kullanım görünümü",
        values: "Değerler",
        bars: "Çubuklar",
        stackProcessors: "Ölçümleri alt alta göster",
        stackTop: "Üst ölçüm",
        stackBottom: "Alt ölçüm",
        addStack: "Yığın ekle",
        removeStack: "Yığını kaldır",
        caption: "Çubuklar CPU, GPU, bellek ve disk kullanımını gösterir. Diğer ölçümler sayısal kalır.",
        customize: "Çubuk renkleri ve sınırları",
        normalColor: "Normal renk",
        mediumColor: "Orta renk",
        highColor: "Yüksek renk",
        mediumFrom: "Orta başlangıcı",
        highFrom: "Yüksek başlangıcı"
    )

    static let ru = MenuBarAppearanceStrings(
        label: "Отображение нагрузки",
        values: "Значения",
        bars: "Шкалы",
        stackProcessors: "Показатели друг под другом",
        stackTop: "Верхний показатель",
        stackBottom: "Нижний показатель",
        addStack: "Добавить группу",
        removeStack: "Удалить группу",
        caption: "Шкалы показывают загрузку CPU, GPU, памяти и диска. Остальные показатели остаются числовыми.",
        customize: "Цвета и пороги шкал",
        normalColor: "Обычный цвет",
        mediumColor: "Средний цвет",
        highColor: "Высокий цвет",
        mediumFrom: "Средний от",
        highFrom: "Высокий от"
    )

    static let es = MenuBarAppearanceStrings(
        label: "Vista de uso",
        values: "Valores",
        bars: "Barras",
        stackProcessors: "Apilar lecturas",
        stackTop: "Lectura superior",
        stackBottom: "Lectura inferior",
        addStack: "Añadir grupo",
        removeStack: "Quitar grupo",
        caption: "Las barras muestran el uso de CPU, GPU, memoria y disco. Las demás lecturas siguen siendo numéricas.",
        customize: "Colores y límites de las barras",
        normalColor: "Color normal",
        mediumColor: "Color medio",
        highColor: "Color alto",
        mediumFrom: "Medio desde",
        highFrom: "Alto desde"
    )

    static let ca = MenuBarAppearanceStrings(
        label: "Visualització de l’ús",
        values: "Valors",
        bars: "Barres",
        stackProcessors: "Apila les lectures",
        stackTop: "Lectura superior",
        stackBottom: "Lectura inferior",
        addStack: "Afegeix una pila",
        removeStack: "Elimina la pila",
        caption: "Les barres s’apliquen a l’ús de la CPU, la GPU, la memòria i el disc. Les altres lectures continuen sent numèriques.",
        customize: "Colors i límits de les barres",
        normalColor: "Color normal",
        mediumColor: "Color mitjà",
        highColor: "Color alt",
        mediumFrom: "Mitjà a partir de",
        highFrom: "Alt a partir de"
    )

    static let sk = MenuBarAppearanceStrings(
        label: "Zobrazenie vyťaženia",
        values: "Hodnoty",
        bars: "Pruhy",
        stackProcessors: "Zobraziť údaje pod sebou",
        stackTop: "Horný údaj",
        stackBottom: "Dolný údaj",
        addStack: "Pridať skupinu",
        removeStack: "Odstrániť skupinu",
        caption: "Pruhy platia pre vyťaženie CPU, GPU, pamäte a disku. Ostatné hodnoty zostávajú číselné.",
        customize: "Farby a limity pruhov",
        normalColor: "Bežná farba",
        mediumColor: "Stredná farba",
        highColor: "Vysoká farba",
        mediumFrom: "Stredná od",
        highFrom: "Vysoká od"
    )

    static let cs = MenuBarAppearanceStrings(
        label: "Zobrazení vytížení",
        values: "Hodnoty",
        bars: "Pruhy",
        stackProcessors: "Zobrazit údaje pod sebou",
        stackTop: "Horní údaj",
        stackBottom: "Dolní údaj",
        addStack: "Přidat skupinu",
        removeStack: "Odstranit skupinu",
        caption: "Pruhy platí pro vytížení CPU, GPU, paměti a disku. Ostatní hodnoty zůstávají číselné.",
        customize: "Barvy a limity pruhů",
        normalColor: "Běžná barva",
        mediumColor: "Střední barva",
        highColor: "Vysoká barva",
        mediumFrom: "Střední od",
        highFrom: "Vysoká od"
    )

    static let de = MenuBarAppearanceStrings(
        label: "Auslastungsanzeige",
        values: "Werte",
        bars: "Balken",
        stackProcessors: "Messwerte stapeln",
        stackTop: "Oberer Messwert",
        stackBottom: "Unterer Messwert",
        addStack: "Stapel hinzufügen",
        removeStack: "Stapel entfernen",
        caption: "Balken zeigen die Auslastung von CPU, GPU, Speicher und Festplatte. Andere Messwerte bleiben numerisch.",
        customize: "Balkenfarben und Grenzwerte",
        normalColor: "Normale Farbe",
        mediumColor: "Mittlere Farbe",
        highColor: "Hohe Farbe",
        mediumFrom: "Mittel ab",
        highFrom: "Hoch ab"
    )

    static let fr = MenuBarAppearanceStrings(
        label: "Affichage de l’utilisation",
        values: "Valeurs",
        bars: "Barres",
        stackProcessors: "Empiler les mesures",
        stackTop: "Mesure du haut",
        stackBottom: "Mesure du bas",
        addStack: "Ajouter un groupe",
        removeStack: "Supprimer le groupe",
        caption: "Les barres indiquent l’utilisation du CPU, du GPU, de la mémoire et du disque. Les autres mesures restent numériques.",
        customize: "Couleurs et seuils des barres",
        normalColor: "Couleur normale",
        mediumColor: "Couleur moyenne",
        highColor: "Couleur élevée",
        mediumFrom: "Moyen à partir de",
        highFrom: "Élevé à partir de"
    )

    static let it = MenuBarAppearanceStrings(
        label: "Visualizzazione utilizzo",
        values: "Valori",
        bars: "Barre",
        stackProcessors: "Impila misurazioni",
        stackTop: "Misurazione superiore",
        stackBottom: "Misurazione inferiore",
        addStack: "Aggiungi gruppo",
        removeStack: "Rimuovi gruppo",
        caption: "Le barre mostrano l’utilizzo di CPU, GPU, memoria e disco. Le altre letture restano numeriche.",
        customize: "Colori e soglie delle barre",
        normalColor: "Colore normale",
        mediumColor: "Colore medio",
        highColor: "Colore alto",
        mediumFrom: "Medio da",
        highFrom: "Alto da"
    )

    static let ja = MenuBarAppearanceStrings(
        label: "使用率の表示",
        values: "数値",
        bars: "バー",
        stackProcessors: "測定値を上下に表示",
        stackTop: "上段の測定値",
        stackBottom: "下段の測定値",
        addStack: "グループを追加",
        removeStack: "グループを削除",
        caption: "CPU、GPU、メモリ、ディスクの使用率をバーで表示します。その他の測定値は数値のままです。",
        customize: "バーの色としきい値",
        normalColor: "通常の色",
        mediumColor: "中程度の色",
        highColor: "高負荷の色",
        mediumFrom: "中程度の開始",
        highFrom: "高負荷の開始"
    )

    static let ko = MenuBarAppearanceStrings(
        label: "사용량 표시",
        values: "값",
        bars: "막대",
        stackProcessors: "측정값을 위아래로 표시",
        stackTop: "위쪽 측정값",
        stackBottom: "아래쪽 측정값",
        addStack: "그룹 추가",
        removeStack: "그룹 제거",
        caption: "CPU, GPU, 메모리 및 디스크 사용량을 막대로 표시합니다. 다른 측정값은 숫자로 유지됩니다.",
        customize: "막대 색상 및 기준",
        normalColor: "보통 색상",
        mediumColor: "중간 색상",
        highColor: "높음 색상",
        mediumFrom: "중간 시작",
        highFrom: "높음 시작"
    )

    static let zhHans = MenuBarAppearanceStrings(
        label: "使用率显示",
        values: "数值",
        bars: "条形",
        stackProcessors: "垂直排列读数",
        stackTop: "上方读数",
        stackBottom: "下方读数",
        addStack: "添加分组",
        removeStack: "移除分组",
        caption: "CPU、GPU、内存和磁盘使用率以条形显示。其他读数保持数字显示。",
        customize: "条形颜色和阈值",
        normalColor: "正常颜色",
        mediumColor: "中等颜色",
        highColor: "高负载颜色",
        mediumFrom: "中等起点",
        highFrom: "高负载起点"
    )

    static let zhTW = MenuBarAppearanceStrings(
        label: "使用率顯示",
        values: "數值",
        bars: "長條",
        stackProcessors: "垂直排列讀數",
        stackTop: "上方讀數",
        stackBottom: "下方讀數",
        addStack: "新增群組",
        removeStack: "移除群組",
        caption: "CPU、GPU、記憶體和磁碟使用率以長條顯示。其他讀數維持數字顯示。",
        customize: "長條顏色和門檻",
        normalColor: "正常顏色",
        mediumColor: "中等顏色",
        highColor: "高負載顏色",
        mediumFrom: "中等起點",
        highFrom: "高負載起點"
    )

    static let zhHK = MenuBarAppearanceStrings(
        label: "使用率顯示",
        values: "數值",
        bars: "長條",
        stackProcessors: "垂直排列讀數",
        stackTop: "上方讀數",
        stackBottom: "下方讀數",
        addStack: "新增群組",
        removeStack: "移除群組",
        caption: "CPU、GPU、記憶體及磁碟使用率以長條顯示。其他讀數維持數字顯示。",
        customize: "長條顏色及門檻",
        normalColor: "正常顏色",
        mediumColor: "中等顏色",
        highColor: "高負載顏色",
        mediumFrom: "中等起點",
        highFrom: "高負載起點"
    )
    static let uk = MenuBarAppearanceStrings(
        label: "Відображення використання",
        values: "Значення",
        bars: "Смуги",
        stackProcessors: "Показники один під одним",
        stackTop: "Верхній показник",
        stackBottom: "Нижній показник",
        addStack: "Додати групу",
        removeStack: "Видалити групу",
        caption: "Смуги застосовуються до використання CPU, GPU, пам’яті та диска. Інші показники залишаються числовими.",
        customize: "Кольори та ліміти смуг",
        normalColor: "Звичайний колір",
        mediumColor: "Середній колір",
        highColor: "Високий колір",
        mediumFrom: "Середній від",
        highFrom: "Високий від"
    )
}
