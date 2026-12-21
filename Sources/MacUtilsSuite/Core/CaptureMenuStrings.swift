// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// The macOS capture tools inside the app's own capture menu, and where their keys change.
struct CaptureMenuStrings {
    let nativeToolHelp: String
    let nativeShortcutsTitle: String
    let nativeShortcutsCaption: String
    let changeShortcuts: String

    static func localized(_ language: AppLanguage) -> CaptureMenuStrings {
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

    static let enUS = CaptureMenuStrings(
        nativeToolHelp: "Open the macOS capture and recording bar (⇧⌘5)",
        nativeShortcutsTitle: "macOS screenshot shortcuts",
        nativeShortcutsCaption: "⇧⌘3 whole screen, ⇧⌘4 area or window, ⇧⌘5 bar with recording. To use other keys, change them in macOS Keyboard settings. The MacUtils Suite panel still appears after each capture.",
        changeShortcuts: "Change keys"
    )

    static let ptBR = CaptureMenuStrings(
        nativeToolHelp: "Abre a barra de captura e gravação do macOS (⇧⌘5)",
        nativeShortcutsTitle: "Atalhos do print do macOS",
        nativeShortcutsCaption: "⇧⌘3 tela inteira, ⇧⌘4 área ou janela, ⇧⌘5 barra com gravação. Para usar outras teclas, troque nos Ajustes de Teclado do macOS. O painel do MacUtils Suite continua aparecendo depois de cada print.",
        changeShortcuts: "Trocar teclas"
    )

    static let tr = CaptureMenuStrings(
        nativeToolHelp: "macOS yakalama ve kayıt çubuğunu açar (⇧⌘5)",
        nativeShortcutsTitle: "macOS ekran görüntüsü kısayolları",
        nativeShortcutsCaption: "⇧⌘3 tüm ekran, ⇧⌘4 alan veya pencere, ⇧⌘5 kayıt içeren çubuk. Başka tuşlar kullanmak için macOS Klavye ayarlarından değiştirin. MacUtils Suite paneli her yakalamadan sonra yine görünür.",
        changeShortcuts: "Tuşları değiştir"
    )

    static let ru = CaptureMenuStrings(
        nativeToolHelp: "Открывает панель снимков и записи экрана macOS (⇧⌘5)",
        nativeShortcutsTitle: "Сочетания клавиш для снимков экрана macOS",
        nativeShortcutsCaption: "⇧⌘3 — весь экран, ⇧⌘4 — область или окно, ⇧⌘5 — панель с записью. Чтобы выбрать другие клавиши, измените их в настройках клавиатуры macOS. Панель MacUtils Suite по-прежнему появится после каждого снимка.",
        changeShortcuts: "Изменить клавиши"
    )

    static let es = CaptureMenuStrings(
        nativeToolHelp: "Abre la barra de captura y grabación de macOS (⇧⌘5)",
        nativeShortcutsTitle: "Atajos de captura de macOS",
        nativeShortcutsCaption: "⇧⌘3 pantalla completa, ⇧⌘4 área o ventana, ⇧⌘5 barra con grabación. Para usar otras teclas, cámbialas en los ajustes de Teclado de macOS. El panel de MacUtils Suite seguirá apareciendo tras cada captura.",
        changeShortcuts: "Cambiar teclas"
    )

    static let sk = CaptureMenuStrings(
        nativeToolHelp: "Otvorí lištu snímok a nahrávania v macOS (⇧⌘5)",
        nativeShortcutsTitle: "Skratky snímok obrazovky v macOS",
        nativeShortcutsCaption: "⇧⌘3 celá obrazovka, ⇧⌘4 oblasť alebo okno, ⇧⌘5 lišta s nahrávaním. Ak chcete iné klávesy, zmeňte ich v nastaveniach klávesnice v macOS. Panel MacUtils Suite sa po každej snímke zobrazí aj naďalej.",
        changeShortcuts: "Zmeniť klávesy"
    )

    static let de = CaptureMenuStrings(
        nativeToolHelp: "Öffnet die Bildschirmfoto- und Aufnahmeleiste von macOS (⇧⌘5)",
        nativeShortcutsTitle: "Bildschirmfoto-Kurzbefehle von macOS",
        nativeShortcutsCaption: "⇧⌘3 ganzer Bildschirm, ⇧⌘4 Bereich oder Fenster, ⇧⌘5 Leiste mit Aufnahme. Für andere Tasten ändere sie in den Tastatureinstellungen von macOS. Das Feld von MacUtils Suite erscheint weiterhin nach jeder Aufnahme.",
        changeShortcuts: "Tasten ändern"
    )

    static let fr = CaptureMenuStrings(
        nativeToolHelp: "Ouvre la barre de capture et d’enregistrement de macOS (⇧⌘5)",
        nativeShortcutsTitle: "Raccourcis de capture de macOS",
        nativeShortcutsCaption: "⇧⌘3 écran entier, ⇧⌘4 zone ou fenêtre, ⇧⌘5 barre avec enregistrement. Pour d’autres touches, modifiez-les dans les réglages Clavier de macOS. Le panneau de MacUtils Suite apparaît toujours après chaque capture.",
        changeShortcuts: "Changer les touches"
    )

    static let it = CaptureMenuStrings(
        nativeToolHelp: "Apre la barra di cattura e registrazione di macOS (⇧⌘5)",
        nativeShortcutsTitle: "Abbreviazioni per le istantanee di macOS",
        nativeShortcutsCaption: "⇧⌘3 schermo intero, ⇧⌘4 area o finestra, ⇧⌘5 barra con registrazione. Per usare altri tasti, cambiali nelle impostazioni Tastiera di macOS. Il pannello di MacUtils Suite compare comunque dopo ogni cattura.",
        changeShortcuts: "Cambia tasti"
    )

    static let ja = CaptureMenuStrings(
        nativeToolHelp: "macOSのスクリーンショットと収録のバーを開きます（⇧⌘5）",
        nativeShortcutsTitle: "macOSのスクリーンショットのショートカット",
        nativeShortcutsCaption: "⇧⌘3で画面全体、⇧⌘4で範囲またはウインドウ、⇧⌘5で収録付きのバー。別のキーにするには、macOSのキーボード設定で変更します。撮影後のMacUtils Suiteのパネルはそのまま表示されます。",
        changeShortcuts: "キーを変更"
    )

    static let ko = CaptureMenuStrings(
        nativeToolHelp: "macOS 캡처 및 녹화 막대를 엽니다(⇧⌘5)",
        nativeShortcutsTitle: "macOS 스크린샷 단축키",
        nativeShortcutsCaption: "⇧⌘3 전체 화면, ⇧⌘4 영역 또는 윈도우, ⇧⌘5 녹화가 포함된 막대. 다른 키를 쓰려면 macOS 키보드 설정에서 바꾸세요. 캡처할 때마다 MacUtils Suite 패널은 계속 나타납니다.",
        changeShortcuts: "키 변경"
    )

    static let uk = CaptureMenuStrings(
        nativeToolHelp: "Відкриває панель знімків і запису екрана macOS (⇧⌘5)",
        nativeShortcutsTitle: "Скорочення для знімків екрана macOS",
        nativeShortcutsCaption: "⇧⌘3 — увесь екран, ⇧⌘4 — область або вікно, ⇧⌘5 — панель із записом. Щоб вибрати інші клавіші, змініть їх у параметрах клавіатури macOS. Панель MacUtils Suite і далі з’являтиметься після кожного знімка.",
        changeShortcuts: "Змінити клавіші"
    )

    static let zhHans = CaptureMenuStrings(
        nativeToolHelp: "打开 macOS 截屏和录屏工具栏（⇧⌘5）",
        nativeShortcutsTitle: "macOS 截屏快捷键",
        nativeShortcutsCaption: "⇧⌘3 截取整个屏幕，⇧⌘4 截取区域或窗口，⇧⌘5 打开带录屏的工具栏。要改用其他按键，请在 macOS 的键盘设置中更改。每次截屏后 MacUtils Suite 面板仍会出现。",
        changeShortcuts: "更改按键"
    )

    static let zhTW = CaptureMenuStrings(
        nativeToolHelp: "打開 macOS 截圖與錄影工具列（⇧⌘5）",
        nativeShortcutsTitle: "macOS 截圖快速鍵",
        nativeShortcutsCaption: "⇧⌘3 擷取整個螢幕，⇧⌘4 擷取區域或視窗，⇧⌘5 打開含錄影的工具列。若要改用其他按鍵，請在 macOS 的鍵盤設定中更改。每次截圖後 MacUtils Suite 面板仍會出現。",
        changeShortcuts: "更改按鍵"
    )

    static let zhHK = zhTW
}
