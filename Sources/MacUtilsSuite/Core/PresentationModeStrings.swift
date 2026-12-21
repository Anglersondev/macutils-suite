// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// Presentation mode: one switch that clears the screen before showing it to others.
struct PresentationModeStrings {
    let title: String
    let hubDescription: String
    let panelCaption: String
    let panelCaptionActive: String
    let start: String
    let stop: String
    let hideDesktopIcons: String
    let hideDock: String
    let hideOtherApps: String
    let keepDisplayAwake: String
    let focusShortcutStart: String
    let focusShortcutEnd: String
    let focusShortcutCaption: String
    let shortcutPlaceholder: String
    let hudOn: String
    let hudOff: String

    static func localized(_ language: AppLanguage) -> PresentationModeStrings {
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

    static let enUS = PresentationModeStrings(
        title: "Presentation Mode",
        hubDescription: "One click before you share your screen: hides desktop icons, the Dock and other apps, and keeps the display on.",
        panelCaption: "A clean screen to show",
        panelCaptionActive: "On. Click to turn off",
        start: "Turn on presentation mode",
        stop: "Turn off presentation mode",
        hideDesktopIcons: "Hide desktop icons",
        hideDock: "Hide the Dock",
        hideOtherApps: "Hide other apps",
        keepDisplayAwake: "Keep the display on",
        focusShortcutStart: "Shortcuts shortcut when turning on",
        focusShortcutEnd: "Shortcuts shortcut when turning off",
        focusShortcutCaption: "To silence notifications, make a shortcut in the Shortcuts app with the Set Focus action and type its name here. Leave it empty if you don’t need it.",
        shortcutPlaceholder: "Shortcut name",
        hudOn: "Presentation mode on",
        hudOff: "Presentation mode off"
    )

    static let ptBR = PresentationModeStrings(
        title: "Modo apresentação",
        hubDescription: "Um clique antes de mostrar a tela: esconde os ícones da mesa, a Dock e os outros apps, e não deixa a tela apagar.",
        panelCaption: "Tela limpa para mostrar",
        panelCaptionActive: "Ligado. Clique para desligar",
        start: "Ligar modo apresentação",
        stop: "Desligar modo apresentação",
        hideDesktopIcons: "Esconder os ícones da mesa",
        hideDock: "Esconder a Dock",
        hideOtherApps: "Esconder os outros apps",
        keepDisplayAwake: "Não deixar a tela apagar",
        focusShortcutStart: "Atalho do app Atalhos ao ligar",
        focusShortcutEnd: "Atalho do app Atalhos ao desligar",
        focusShortcutCaption: "Para silenciar as notificações, crie no app Atalhos um atalho com a ação Definir Foco e escreva o nome dele aqui. Deixe em branco se não precisar.",
        shortcutPlaceholder: "Nome do atalho",
        hudOn: "Modo apresentação ligado",
        hudOff: "Modo apresentação desligado"
    )

    static let tr = PresentationModeStrings(
        title: "Sunum Modu",
        hubDescription: "Ekranınızı paylaşmadan önce tek tık: masaüstü simgelerini, Dock’u ve diğer uygulamaları gizler, ekranı açık tutar.",
        panelCaption: "Göstermek için temiz bir ekran",
        panelCaptionActive: "Açık. Kapatmak için tıklayın",
        start: "Sunum modunu aç",
        stop: "Sunum modunu kapat",
        hideDesktopIcons: "Masaüstü simgelerini gizle",
        hideDock: "Dock’u gizle",
        hideOtherApps: "Diğer uygulamaları gizle",
        keepDisplayAwake: "Ekranı açık tut",
        focusShortcutStart: "Açarken Kestirmeler kestirmesi",
        focusShortcutEnd: "Kapatırken Kestirmeler kestirmesi",
        focusShortcutCaption: "Bildirimleri susturmak için Kestirmeler uygulamasında Odak Ayarla eylemiyle bir kestirme oluşturun ve adını buraya yazın. Gerekmiyorsa boş bırakın.",
        shortcutPlaceholder: "Kestirme adı",
        hudOn: "Sunum modu açık",
        hudOff: "Sunum modu kapalı"
    )

    static let ru = PresentationModeStrings(
        title: "Режим презентации",
        hubDescription: "Один щелчок перед показом экрана: скрывает значки на рабочем столе, Dock и другие приложения и не даёт экрану погаснуть.",
        panelCaption: "Чистый экран для показа",
        panelCaptionActive: "Включён. Нажмите, чтобы выключить",
        start: "Включить режим презентации",
        stop: "Выключить режим презентации",
        hideDesktopIcons: "Скрыть значки на рабочем столе",
        hideDock: "Скрыть Dock",
        hideOtherApps: "Скрыть другие приложения",
        keepDisplayAwake: "Не гасить экран",
        focusShortcutStart: "Быстрая команда при включении",
        focusShortcutEnd: "Быстрая команда при выключении",
        focusShortcutCaption: "Чтобы заглушить уведомления, создайте в приложении «Быстрые команды» команду с действием «Задать фокусирование» и впишите её название сюда. Оставьте пустым, если не нужно.",
        shortcutPlaceholder: "Название команды",
        hudOn: "Режим презентации включён",
        hudOff: "Режим презентации выключен"
    )

    static let es = PresentationModeStrings(
        title: "Modo presentación",
        hubDescription: "Un clic antes de mostrar tu pantalla: oculta los iconos del escritorio, el Dock y las demás apps, y no deja que la pantalla se apague.",
        panelCaption: "Pantalla limpia para mostrar",
        panelCaptionActive: "Activado. Haz clic para desactivar",
        start: "Activar modo presentación",
        stop: "Desactivar modo presentación",
        hideDesktopIcons: "Ocultar los iconos del escritorio",
        hideDock: "Ocultar el Dock",
        hideOtherApps: "Ocultar las demás apps",
        keepDisplayAwake: "No dejar que la pantalla se apague",
        focusShortcutStart: "Atajo de la app Atajos al activar",
        focusShortcutEnd: "Atajo de la app Atajos al desactivar",
        focusShortcutCaption: "Para silenciar las notificaciones, crea en la app Atajos un atajo con la acción Definir enfoque y escribe su nombre aquí. Déjalo vacío si no lo necesitas.",
        shortcutPlaceholder: "Nombre del atajo",
        hudOn: "Modo presentación activado",
        hudOff: "Modo presentación desactivado"
    )

    static let sk = PresentationModeStrings(
        title: "Režim prezentácie",
        hubDescription: "Jedno kliknutie pred zdieľaním obrazovky: skryje ikony na ploche, Dock a ostatné aplikácie a nedovolí obrazovke zhasnúť.",
        panelCaption: "Čistá obrazovka na ukážku",
        panelCaptionActive: "Zapnuté. Kliknutím vypnete",
        start: "Zapnúť režim prezentácie",
        stop: "Vypnúť režim prezentácie",
        hideDesktopIcons: "Skryť ikony na ploche",
        hideDock: "Skryť Dock",
        hideOtherApps: "Skryť ostatné aplikácie",
        keepDisplayAwake: "Nenechať obrazovku zhasnúť",
        focusShortcutStart: "Skratka z aplikácie Skratky pri zapnutí",
        focusShortcutEnd: "Skratka z aplikácie Skratky pri vypnutí",
        focusShortcutCaption: "Ak chcete stlmiť hlásenia, vytvorte v aplikácii Skratky skratku s akciou Nastaviť sústredenie a napíšte sem jej názov. Ak to netreba, nechajte prázdne.",
        shortcutPlaceholder: "Názov skratky",
        hudOn: "Režim prezentácie zapnutý",
        hudOff: "Režim prezentácie vypnutý"
    )

    static let de = PresentationModeStrings(
        title: "Präsentationsmodus",
        hubDescription: "Ein Klick, bevor du deinen Bildschirm zeigst: blendet Schreibtischsymbole, das Dock und andere Apps aus und lässt den Bildschirm an.",
        panelCaption: "Ein aufgeräumter Bildschirm zum Zeigen",
        panelCaptionActive: "An. Klicken zum Ausschalten",
        start: "Präsentationsmodus einschalten",
        stop: "Präsentationsmodus ausschalten",
        hideDesktopIcons: "Schreibtischsymbole ausblenden",
        hideDock: "Dock ausblenden",
        hideOtherApps: "Andere Apps ausblenden",
        keepDisplayAwake: "Bildschirm anlassen",
        focusShortcutStart: "Kurzbefehl beim Einschalten",
        focusShortcutEnd: "Kurzbefehl beim Ausschalten",
        focusShortcutCaption: "Um Mitteilungen stummzuschalten, erstelle in der App Kurzbefehle einen Kurzbefehl mit der Aktion „Fokus festlegen“ und trage seinen Namen hier ein. Leer lassen, wenn du es nicht brauchst.",
        shortcutPlaceholder: "Name des Kurzbefehls",
        hudOn: "Präsentationsmodus an",
        hudOff: "Präsentationsmodus aus"
    )

    static let fr = PresentationModeStrings(
        title: "Mode présentation",
        hubDescription: "Un clic avant de montrer votre écran\u{00A0}: masque les icônes du bureau, le Dock et les autres apps, et garde l’écran allumé.",
        panelCaption: "Un écran net à montrer",
        panelCaptionActive: "Activé. Cliquez pour désactiver",
        start: "Activer le mode présentation",
        stop: "Désactiver le mode présentation",
        hideDesktopIcons: "Masquer les icônes du bureau",
        hideDock: "Masquer le Dock",
        hideOtherApps: "Masquer les autres apps",
        keepDisplayAwake: "Garder l’écran allumé",
        focusShortcutStart: "Raccourci de l’app Raccourcis à l’activation",
        focusShortcutEnd: "Raccourci de l’app Raccourcis à la désactivation",
        focusShortcutCaption: "Pour couper les notifications, créez dans l’app Raccourcis un raccourci avec l’action Définir la concentration et saisissez son nom ici. Laissez vide si vous n’en avez pas besoin.",
        shortcutPlaceholder: "Nom du raccourci",
        hudOn: "Mode présentation activé",
        hudOff: "Mode présentation désactivé"
    )

    static let it = PresentationModeStrings(
        title: "Modalità presentazione",
        hubDescription: "Un clic prima di mostrare lo schermo: nasconde le icone della scrivania, il Dock e le altre app, e tiene acceso lo schermo.",
        panelCaption: "Uno schermo pulito da mostrare",
        panelCaptionActive: "Attiva. Fai clic per disattivare",
        start: "Attiva modalità presentazione",
        stop: "Disattiva modalità presentazione",
        hideDesktopIcons: "Nascondi le icone della scrivania",
        hideDock: "Nascondi il Dock",
        hideOtherApps: "Nascondi le altre app",
        keepDisplayAwake: "Tieni acceso lo schermo",
        focusShortcutStart: "Comando rapido all’attivazione",
        focusShortcutEnd: "Comando rapido alla disattivazione",
        focusShortcutCaption: "Per silenziare le notifiche, crea nell’app Comandi Rapidi un comando con l’azione Imposta full immersion e scrivi qui il suo nome. Lascia vuoto se non serve.",
        shortcutPlaceholder: "Nome del comando",
        hudOn: "Modalità presentazione attiva",
        hudOff: "Modalità presentazione disattivata"
    )

    static let ja = PresentationModeStrings(
        title: "プレゼンテーションモード",
        hubDescription: "画面を見せる前にワンクリック。デスクトップのアイコン、Dock、ほかのアプリを隠し、画面を消灯させません。",
        panelCaption: "見せるためのすっきりした画面",
        panelCaptionActive: "オン。クリックでオフ",
        start: "プレゼンテーションモードをオン",
        stop: "プレゼンテーションモードをオフ",
        hideDesktopIcons: "デスクトップのアイコンを隠す",
        hideDock: "Dockを隠す",
        hideOtherApps: "ほかのアプリを隠す",
        keepDisplayAwake: "画面を消灯させない",
        focusShortcutStart: "オンにするときのショートカット",
        focusShortcutEnd: "オフにするときのショートカット",
        focusShortcutCaption: "通知を止めるには、ショートカットAppで「集中モードを設定」アクションを使ったショートカットを作り、その名前をここに入力します。不要なら空欄のままにしてください。",
        shortcutPlaceholder: "ショートカット名",
        hudOn: "プレゼンテーションモード オン",
        hudOff: "プレゼンテーションモード オフ"
    )

    static let ko = PresentationModeStrings(
        title: "프레젠테이션 모드",
        hubDescription: "화면을 보여 주기 전에 한 번 클릭: 데스크탑 아이콘, Dock, 다른 앱을 가리고 화면이 꺼지지 않게 합니다.",
        panelCaption: "보여 주기 좋은 깔끔한 화면",
        panelCaptionActive: "켜짐. 클릭하여 끄기",
        start: "프레젠테이션 모드 켜기",
        stop: "프레젠테이션 모드 끄기",
        hideDesktopIcons: "데스크탑 아이콘 가리기",
        hideDock: "Dock 가리기",
        hideOtherApps: "다른 앱 가리기",
        keepDisplayAwake: "화면 켜 두기",
        focusShortcutStart: "켤 때 실행할 단축어",
        focusShortcutEnd: "끌 때 실행할 단축어",
        focusShortcutCaption: "알림을 끄려면 단축어 앱에서 “집중 모드 설정” 동작으로 단축어를 만들고 이름을 여기에 입력하세요. 필요 없으면 비워 두세요.",
        shortcutPlaceholder: "단축어 이름",
        hudOn: "프레젠테이션 모드 켜짐",
        hudOff: "프레젠테이션 모드 꺼짐"
    )

    static let uk = PresentationModeStrings(
        title: "Режим презентації",
        hubDescription: "Один клік перед показом екрана: ховає значки на робочому столі, Dock та інші програми й не дає екрану згаснути.",
        panelCaption: "Чистий екран для показу",
        panelCaptionActive: "Увімкнено. Натисніть, щоб вимкнути",
        start: "Увімкнути режим презентації",
        stop: "Вимкнути режим презентації",
        hideDesktopIcons: "Сховати значки на робочому столі",
        hideDock: "Сховати Dock",
        hideOtherApps: "Сховати інші програми",
        keepDisplayAwake: "Не гасити екран",
        focusShortcutStart: "Швидка команда під час увімкнення",
        focusShortcutEnd: "Швидка команда під час вимкнення",
        focusShortcutCaption: "Щоб вимкнути сповіщення, створіть у програмі «Швидкі команди» команду з дією «Задати режим зосередження» і впишіть її назву сюди. Залиште порожнім, якщо не потрібно.",
        shortcutPlaceholder: "Назва команди",
        hudOn: "Режим презентації увімкнено",
        hudOff: "Режим презентації вимкнено"
    )

    static let zhHans = PresentationModeStrings(
        title: "演示模式",
        hubDescription: "在共享屏幕前点一下：隐藏桌面图标、程序坞和其他 App，并让显示器保持常亮。",
        panelCaption: "干净的屏幕，方便展示",
        panelCaptionActive: "已打开。点按以关闭",
        start: "打开演示模式",
        stop: "关闭演示模式",
        hideDesktopIcons: "隐藏桌面图标",
        hideDock: "隐藏程序坞",
        hideOtherApps: "隐藏其他 App",
        keepDisplayAwake: "保持显示器常亮",
        focusShortcutStart: "打开时运行的快捷指令",
        focusShortcutEnd: "关闭时运行的快捷指令",
        focusShortcutCaption: "要静音通知，请在“快捷指令” App 中用“设定专注模式”操作创建快捷指令，并在此输入其名称。不需要时请留空。",
        shortcutPlaceholder: "快捷指令名称",
        hudOn: "演示模式已打开",
        hudOff: "演示模式已关闭"
    )

    static let zhTW = PresentationModeStrings(
        title: "簡報模式",
        hubDescription: "在分享螢幕前按一下：隱藏桌面圖像、Dock 和其他 App，並讓顯示器保持開啟。",
        panelCaption: "乾淨的螢幕，方便展示",
        panelCaptionActive: "已開啟。按一下以關閉",
        start: "開啟簡報模式",
        stop: "關閉簡報模式",
        hideDesktopIcons: "隱藏桌面圖像",
        hideDock: "隱藏 Dock",
        hideOtherApps: "隱藏其他 App",
        keepDisplayAwake: "讓顯示器保持開啟",
        focusShortcutStart: "開啟時執行的捷徑",
        focusShortcutEnd: "關閉時執行的捷徑",
        focusShortcutCaption: "若要靜音通知，請在「捷徑」App 中用「設定專注模式」動作建立捷徑，並在此輸入其名稱。不需要時請留空。",
        shortcutPlaceholder: "捷徑名稱",
        hudOn: "簡報模式已開啟",
        hudOff: "簡報模式已關閉"
    )

    static let zhHK = zhTW
}
