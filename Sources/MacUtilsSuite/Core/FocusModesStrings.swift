// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// Modes: named setups (work, meeting, game) that open and close apps, tidy windows and run a Shortcuts shortcut in one click.
struct FocusModesStrings {
    let title: String
    let hubDescription: String
    let panelCaption: String
    let activeFormat: String
    let add: String
    let edit: String
    let delete: String
    let done: String
    let stop: String
    let name: String
    let icon: String
    let openApps: String
    let quitApps: String
    let addApp: String
    let hideOthers: String
    let layout: String
    let layoutNone: String
    let startShortcut: String
    let endShortcut: String
    let shortcutCaption: String
    let empty: String
    let caption: String
    let presetWork: String
    let presetMeeting: String
    let presetGame: String

    static func localized(_ language: AppLanguage) -> FocusModesStrings {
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

    static let enUS = FocusModesStrings(
        title: "Modes",
        hubDescription: "Switch how your Mac is set up in one click: open your work apps, close distractions and put windows where you like them.",
        panelCaption: "Work, meeting, game",
        activeFormat: "%@ is on",
        add: "New mode",
        edit: "Edit",
        delete: "Delete",
        done: "Done",
        stop: "Turn off mode",
        name: "Name",
        icon: "Icon",
        openApps: "Open these apps",
        quitApps: "Quit these apps",
        addApp: "Add app…",
        hideOthers: "Hide other apps",
        layout: "Arrange windows with",
        layoutNone: "Leave windows as they are",
        startShortcut: "Shortcuts shortcut when turning on",
        endShortcut: "Shortcuts shortcut when turning off",
        shortcutCaption: "Use the Set Focus action in the Shortcuts app to turn on Do Not Disturb with the mode.",
        empty: "No modes yet. Create one to start.",
        caption: "Turning a mode off brings hidden apps back. Apps it quit stay closed.",
        presetWork: "Work",
        presetMeeting: "Meeting",
        presetGame: "Game"
    )

    static let ptBR = FocusModesStrings(
        title: "Modos",
        hubDescription: "Troque o jeito do Mac com um clique: abra os apps do trabalho, feche as distrações e deixe as janelas onde você gosta.",
        panelCaption: "Trabalho, reunião, jogo",
        activeFormat: "%@ ligado",
        add: "Novo modo",
        edit: "Editar",
        delete: "Apagar",
        done: "Pronto",
        stop: "Desligar modo",
        name: "Nome",
        icon: "Ícone",
        openApps: "Abrir estes apps",
        quitApps: "Fechar estes apps",
        addApp: "Adicionar app…",
        hideOthers: "Esconder os outros apps",
        layout: "Arrumar as janelas com",
        layoutNone: "Não mexer nas janelas",
        startShortcut: "Atalho do app Atalhos ao ligar",
        endShortcut: "Atalho do app Atalhos ao desligar",
        shortcutCaption: "Use a ação Definir Foco no app Atalhos para ligar o Não Perturbe junto com o modo.",
        empty: "Nenhum modo ainda. Crie um para começar.",
        caption: "Ao desligar um modo, os apps escondidos voltam. Os apps fechados continuam fechados.",
        presetWork: "Trabalho",
        presetMeeting: "Reunião",
        presetGame: "Jogo"
    )

    static let tr = FocusModesStrings(
        title: "Modlar",
        hubDescription: "Mac’inizin düzenini tek tıkla değiştirin: iş uygulamalarını açın, dikkat dağıtanları kapatın ve pencereleri sevdiğiniz yere koyun.",
        panelCaption: "İş, toplantı, oyun",
        activeFormat: "%@ açık",
        add: "Yeni mod",
        edit: "Düzenle",
        delete: "Sil",
        done: "Bitti",
        stop: "Modu kapat",
        name: "Ad",
        icon: "Simge",
        openApps: "Bu uygulamaları aç",
        quitApps: "Bu uygulamalardan çık",
        addApp: "Uygulama ekle…",
        hideOthers: "Diğer uygulamaları gizle",
        layout: "Pencereleri şununla düzenle",
        layoutNone: "Pencerelere dokunma",
        startShortcut: "Açarken Kestirmeler kestirmesi",
        endShortcut: "Kapatırken Kestirmeler kestirmesi",
        shortcutCaption: "Mod ile birlikte Rahatsız Etme’yi açmak için Kestirmeler uygulamasında Odak Ayarla eylemini kullanın.",
        empty: "Henüz mod yok. Başlamak için bir tane oluşturun.",
        caption: "Bir modu kapatmak gizlenen uygulamaları geri getirir. Çıkılan uygulamalar kapalı kalır.",
        presetWork: "İş",
        presetMeeting: "Toplantı",
        presetGame: "Oyun"
    )

    static let ru = FocusModesStrings(
        title: "Режимы",
        hubDescription: "Меняйте настройку Mac одним щелчком: откройте рабочие приложения, закройте отвлекающие и расставьте окна как вам удобно.",
        panelCaption: "Работа, встреча, игра",
        activeFormat: "Включён режим «%@»",
        add: "Новый режим",
        edit: "Изменить",
        delete: "Удалить",
        done: "Готово",
        stop: "Выключить режим",
        name: "Название",
        icon: "Значок",
        openApps: "Открыть эти приложения",
        quitApps: "Завершить эти приложения",
        addApp: "Добавить приложение…",
        hideOthers: "Скрыть другие приложения",
        layout: "Расставить окна по",
        layoutNone: "Не трогать окна",
        startShortcut: "Быстрая команда при включении",
        endShortcut: "Быстрая команда при выключении",
        shortcutCaption: "Используйте действие «Задать фокусирование» в «Быстрых командах», чтобы включать «Не беспокоить» вместе с режимом.",
        empty: "Режимов пока нет. Создайте первый.",
        caption: "При выключении режима скрытые приложения возвращаются. Завершённые остаются закрытыми.",
        presetWork: "Работа",
        presetMeeting: "Встреча",
        presetGame: "Игра"
    )

    static let es = FocusModesStrings(
        title: "Modos",
        hubDescription: "Cambia cómo está tu Mac con un clic: abre las apps del trabajo, cierra las distracciones y deja las ventanas donde te gusta.",
        panelCaption: "Trabajo, reunión, juego",
        activeFormat: "%@ activado",
        add: "Nuevo modo",
        edit: "Editar",
        delete: "Eliminar",
        done: "Listo",
        stop: "Desactivar modo",
        name: "Nombre",
        icon: "Icono",
        openApps: "Abrir estas apps",
        quitApps: "Cerrar estas apps",
        addApp: "Añadir app…",
        hideOthers: "Ocultar las demás apps",
        layout: "Ordenar las ventanas con",
        layoutNone: "No tocar las ventanas",
        startShortcut: "Atajo de la app Atajos al activar",
        endShortcut: "Atajo de la app Atajos al desactivar",
        shortcutCaption: "Usa la acción Definir enfoque en la app Atajos para activar No molestar junto con el modo.",
        empty: "Aún no hay modos. Crea uno para empezar.",
        caption: "Al desactivar un modo, las apps ocultas vuelven. Las apps cerradas siguen cerradas.",
        presetWork: "Trabajo",
        presetMeeting: "Reunión",
        presetGame: "Juego"
    )

    static let sk = FocusModesStrings(
        title: "Režimy",
        hubDescription: "Zmeňte nastavenie Macu jedným kliknutím: otvorte pracovné aplikácie, zavrite rušivé a rozložte okná podľa seba.",
        panelCaption: "Práca, porada, hra",
        activeFormat: "Režim %@ je zapnutý",
        add: "Nový režim",
        edit: "Upraviť",
        delete: "Vymazať",
        done: "Hotovo",
        stop: "Vypnúť režim",
        name: "Názov",
        icon: "Ikona",
        openApps: "Otvoriť tieto aplikácie",
        quitApps: "Ukončiť tieto aplikácie",
        addApp: "Pridať aplikáciu…",
        hideOthers: "Skryť ostatné aplikácie",
        layout: "Rozložiť okná podľa",
        layoutNone: "Nemeniť okná",
        startShortcut: "Skratka z aplikácie Skratky pri zapnutí",
        endShortcut: "Skratka z aplikácie Skratky pri vypnutí",
        shortcutCaption: "Akciou Nastaviť sústredenie v aplikácii Skratky zapnete Nerušiť spolu s režimom.",
        empty: "Zatiaľ žiadne režimy. Vytvorte prvý.",
        caption: "Po vypnutí režimu sa skryté aplikácie vrátia. Ukončené zostanú zavreté.",
        presetWork: "Práca",
        presetMeeting: "Porada",
        presetGame: "Hra"
    )

    static let de = FocusModesStrings(
        title: "Modi",
        hubDescription: "Ändere mit einem Klick, wie dein Mac eingerichtet ist: Arbeits-Apps öffnen, Ablenkungen schließen und Fenster dorthin legen, wo du sie magst.",
        panelCaption: "Arbeit, Meeting, Spiel",
        activeFormat: "%@ ist an",
        add: "Neuer Modus",
        edit: "Bearbeiten",
        delete: "Löschen",
        done: "Fertig",
        stop: "Modus ausschalten",
        name: "Name",
        icon: "Symbol",
        openApps: "Diese Apps öffnen",
        quitApps: "Diese Apps beenden",
        addApp: "App hinzufügen …",
        hideOthers: "Andere Apps ausblenden",
        layout: "Fenster anordnen mit",
        layoutNone: "Fenster nicht verändern",
        startShortcut: "Kurzbefehl beim Einschalten",
        endShortcut: "Kurzbefehl beim Ausschalten",
        shortcutCaption: "Nutze die Aktion „Fokus festlegen“ in der App Kurzbefehle, um „Nicht stören“ mit dem Modus einzuschalten.",
        empty: "Noch keine Modi. Erstelle einen, um loszulegen.",
        caption: "Beim Ausschalten kommen ausgeblendete Apps zurück. Beendete Apps bleiben geschlossen.",
        presetWork: "Arbeit",
        presetMeeting: "Meeting",
        presetGame: "Spiel"
    )

    static let fr = FocusModesStrings(
        title: "Modes",
        hubDescription: "Changez la configuration de votre Mac en un clic\u{00A0}: ouvrez vos apps de travail, fermez les distractions et placez les fenêtres où vous les aimez.",
        panelCaption: "Travail, réunion, jeu",
        activeFormat: "%@ activé",
        add: "Nouveau mode",
        edit: "Modifier",
        delete: "Supprimer",
        done: "Terminé",
        stop: "Désactiver le mode",
        name: "Nom",
        icon: "Icône",
        openApps: "Ouvrir ces apps",
        quitApps: "Quitter ces apps",
        addApp: "Ajouter une app…",
        hideOthers: "Masquer les autres apps",
        layout: "Disposer les fenêtres avec",
        layoutNone: "Ne pas toucher aux fenêtres",
        startShortcut: "Raccourci de l’app Raccourcis à l’activation",
        endShortcut: "Raccourci de l’app Raccourcis à la désactivation",
        shortcutCaption: "Utilisez l’action Définir la concentration dans l’app Raccourcis pour activer Ne pas déranger avec le mode.",
        empty: "Aucun mode pour l’instant. Créez-en un pour commencer.",
        caption: "Désactiver un mode fait revenir les apps masquées. Les apps quittées restent fermées.",
        presetWork: "Travail",
        presetMeeting: "Réunion",
        presetGame: "Jeu"
    )

    static let it = FocusModesStrings(
        title: "Modalità",
        hubDescription: "Cambia l’assetto del Mac con un clic: apri le app di lavoro, chiudi le distrazioni e metti le finestre dove ti piacciono.",
        panelCaption: "Lavoro, riunione, gioco",
        activeFormat: "%@ attiva",
        add: "Nuova modalità",
        edit: "Modifica",
        delete: "Elimina",
        done: "Fine",
        stop: "Disattiva modalità",
        name: "Nome",
        icon: "Icona",
        openApps: "Apri queste app",
        quitApps: "Chiudi queste app",
        addApp: "Aggiungi app…",
        hideOthers: "Nascondi le altre app",
        layout: "Disponi le finestre con",
        layoutNone: "Non toccare le finestre",
        startShortcut: "Comando rapido all’attivazione",
        endShortcut: "Comando rapido alla disattivazione",
        shortcutCaption: "Usa l’azione Imposta full immersion nell’app Comandi Rapidi per attivare Non disturbare con la modalità.",
        empty: "Ancora nessuna modalità. Creane una per iniziare.",
        caption: "Disattivando una modalità le app nascoste tornano. Le app chiuse restano chiuse.",
        presetWork: "Lavoro",
        presetMeeting: "Riunione",
        presetGame: "Gioco"
    )

    static let ja = FocusModesStrings(
        title: "モード",
        hubDescription: "ワンクリックでMacの使い方を切り替え。仕事のアプリを開き、気が散るアプリを閉じ、ウインドウを好きな配置にします。",
        panelCaption: "仕事、会議、ゲーム",
        activeFormat: "%@ がオン",
        add: "新規モード",
        edit: "編集",
        delete: "削除",
        done: "完了",
        stop: "モードをオフ",
        name: "名前",
        icon: "アイコン",
        openApps: "これらのアプリを開く",
        quitApps: "これらのアプリを終了",
        addApp: "アプリを追加…",
        hideOthers: "ほかのアプリを隠す",
        layout: "ウインドウの配置",
        layoutNone: "ウインドウはそのまま",
        startShortcut: "オンにするときのショートカット",
        endShortcut: "オフにするときのショートカット",
        shortcutCaption: "ショートカットAppの「集中モードを設定」アクションを使うと、モードと一緒におやすみモードをオンにできます。",
        empty: "まだモードがありません。作成して始めましょう。",
        caption: "モードをオフにすると隠したアプリは戻ります。終了したアプリは閉じたままです。",
        presetWork: "仕事",
        presetMeeting: "会議",
        presetGame: "ゲーム"
    )

    static let ko = FocusModesStrings(
        title: "모드",
        hubDescription: "클릭 한 번으로 Mac 환경을 바꾸세요. 업무 앱을 열고, 방해 요소를 닫고, 윈도우를 원하는 곳에 둡니다.",
        panelCaption: "업무, 회의, 게임",
        activeFormat: "%@ 켜짐",
        add: "새로운 모드",
        edit: "편집",
        delete: "삭제",
        done: "완료",
        stop: "모드 끄기",
        name: "이름",
        icon: "아이콘",
        openApps: "이 앱 열기",
        quitApps: "이 앱 종료",
        addApp: "앱 추가…",
        hideOthers: "다른 앱 가리기",
        layout: "윈도우 정리 방식",
        layoutNone: "윈도우는 그대로 두기",
        startShortcut: "켤 때 실행할 단축어",
        endShortcut: "끌 때 실행할 단축어",
        shortcutCaption: "단축어 앱의 “집중 모드 설정” 동작을 사용하면 모드와 함께 방해 금지 모드를 켤 수 있습니다.",
        empty: "아직 모드가 없습니다. 하나 만들어 시작하세요.",
        caption: "모드를 끄면 가렸던 앱이 돌아옵니다. 종료한 앱은 닫힌 채로 남습니다.",
        presetWork: "업무",
        presetMeeting: "회의",
        presetGame: "게임"
    )

    static let uk = FocusModesStrings(
        title: "Режими",
        hubDescription: "Змінюйте налаштування Mac одним кліком: відкрийте робочі програми, закрийте відволікальні й розставте вікна як вам зручно.",
        panelCaption: "Робота, зустріч, гра",
        activeFormat: "Увімкнено режим «%@»",
        add: "Новий режим",
        edit: "Змінити",
        delete: "Видалити",
        done: "Готово",
        stop: "Вимкнути режим",
        name: "Назва",
        icon: "Значок",
        openApps: "Відкрити ці програми",
        quitApps: "Завершити ці програми",
        addApp: "Додати програму…",
        hideOthers: "Сховати інші програми",
        layout: "Розставити вікна за",
        layoutNone: "Не чіпати вікна",
        startShortcut: "Швидка команда під час увімкнення",
        endShortcut: "Швидка команда під час вимкнення",
        shortcutCaption: "Використайте дію «Задати режим зосередження» у «Швидких командах», щоб вмикати «Не турбувати» разом із режимом.",
        empty: "Режимів поки немає. Створіть перший.",
        caption: "Після вимкнення режиму сховані програми повертаються. Завершені залишаються закритими.",
        presetWork: "Робота",
        presetMeeting: "Зустріч",
        presetGame: "Гра"
    )

    static let zhHans = FocusModesStrings(
        title: "模式",
        hubDescription: "一键切换 Mac 的使用方式：打开工作 App、关闭分心的 App，并把窗口放到你喜欢的位置。",
        panelCaption: "工作、会议、游戏",
        activeFormat: "“%@”已打开",
        add: "新建模式",
        edit: "编辑",
        delete: "删除",
        done: "完成",
        stop: "关闭模式",
        name: "名称",
        icon: "图标",
        openApps: "打开这些 App",
        quitApps: "退出这些 App",
        addApp: "添加 App…",
        hideOthers: "隐藏其他 App",
        layout: "窗口排列方式",
        layoutNone: "不调整窗口",
        startShortcut: "打开时运行的快捷指令",
        endShortcut: "关闭时运行的快捷指令",
        shortcutCaption: "在“快捷指令” App 中使用“设定专注模式”操作，即可随模式一起打开勿扰模式。",
        empty: "还没有模式。创建一个开始吧。",
        caption: "关闭模式后，被隐藏的 App 会回来。已退出的 App 保持关闭。",
        presetWork: "工作",
        presetMeeting: "会议",
        presetGame: "游戏"
    )

    static let zhTW = FocusModesStrings(
        title: "模式",
        hubDescription: "一鍵切換 Mac 的使用方式：打開工作 App、關閉分心的 App，並把視窗放到你喜歡的位置。",
        panelCaption: "工作、會議、遊戲",
        activeFormat: "「%@」已開啟",
        add: "新增模式",
        edit: "編輯",
        delete: "刪除",
        done: "完成",
        stop: "關閉模式",
        name: "名稱",
        icon: "圖像",
        openApps: "打開這些 App",
        quitApps: "結束這些 App",
        addApp: "加入 App⋯",
        hideOthers: "隱藏其他 App",
        layout: "視窗排列方式",
        layoutNone: "不調整視窗",
        startShortcut: "開啟時執行的捷徑",
        endShortcut: "關閉時執行的捷徑",
        shortcutCaption: "在「捷徑」App 中使用「設定專注模式」動作，即可隨模式一起開啟勿擾模式。",
        empty: "還沒有模式。建立一個開始吧。",
        caption: "關閉模式後，被隱藏的 App 會回來。已結束的 App 保持關閉。",
        presetWork: "工作",
        presetMeeting: "會議",
        presetGame: "遊戲"
    )

    static let zhHK = zhTW
}
