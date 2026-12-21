// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// Text for key remapping: its page in Settings and its tile in Features.
struct KeyRemapStrings {
    let pageTitle: String
    let hubDescription: String
    let enableLabel: String
    let enableCaption: String
    let activeNow: String
    let addButton: String
    let originalPlaceholder: String
    let newPlaceholder: String
    let emptyCaption: String
    let duplicateNote: String
    let pausedNote: String
    let modifiersNote: String
    let openKeyboardSettings: String
    let removeButton: String
    let visualKeyboard: String

    static func localized(_ language: AppLanguage) -> KeyRemapStrings {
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

    static let enUS = KeyRemapStrings(
        pageTitle: "Key remapping",
        hubDescription: "Make one key act as another key or shortcut.",
        enableLabel: "Remap keys",
        enableCaption: "Pick a key and assign another key, a shortcut, or an action. The original key stops doing what it did before.",
        activeNow: "Remapping is active",
        addButton: "Add a key",
        originalPlaceholder: "Key to change",
        newPlaceholder: "New key or shortcut",
        emptyCaption: "Add a key, record it in the first field, then choose an action or record a destination. Press Fn–Delete to record Forward Delete.",
        duplicateNote: "That key already has a rule.",
        pausedNote: "Remapping pauses while this window is in front, so a rule can always be fixed.",
        modifiersNote: "To swap ⌘, ⌥, ⌃ or Caps Lock, macOS already has it: System Settings › Keyboard › Keyboard Shortcuts › Modifier Keys.",
        openKeyboardSettings: "Open Keyboard Settings",
        removeButton: "Remove",
        visualKeyboard: "On-screen keyboard"
    )

    static let ptBR = KeyRemapStrings(
        pageTitle: "Remapear teclas",
        hubDescription: "Faça uma tecla agir como outra tecla ou atalho.",
        enableLabel: "Remapear teclas",
        enableCaption: "Escolha uma tecla e atribua outra tecla, um atalho ou uma ação. A tecla original deixa de fazer o que fazia antes.",
        activeNow: "O remapeamento está ativo",
        addButton: "Adicionar tecla",
        originalPlaceholder: "Tecla a trocar",
        newPlaceholder: "Nova tecla ou atalho",
        emptyCaption: "Adicione uma tecla, grave no primeiro campo e depois escolha uma ação ou grave o destino. Use Fn + Delete para gravar Apagar à frente.",
        duplicateNote: "Essa tecla já tem uma regra.",
        pausedNote: "O remapeamento pausa enquanto esta janela está na frente, então sempre dá para corrigir uma regra.",
        modifiersNote: "Para trocar ⌘, ⌥, ⌃ ou Caps Lock, o macOS já faz isso: Ajustes do Sistema › Teclado › Atalhos de Teclado › Teclas Modificadoras.",
        openKeyboardSettings: "Abrir Ajustes do Teclado",
        removeButton: "Remover",
        visualKeyboard: "Teclado visual"
    )

    static let tr = KeyRemapStrings(
        pageTitle: "Tuş eşleme",
        hubDescription: "Bir tuşun başka bir tuş veya kısayol gibi davranmasını sağlayın.",
        enableLabel: "Tuşları yeniden eşle",
        enableCaption: "Bir tuş ve neye dönüşeceğini seçin. Özgün tuş artık eskiden yaptığını yapmaz.",
        activeNow: "Eşleme etkin",
        addButton: "Tuş ekle",
        originalPlaceholder: "Değiştirilecek tuş",
        newPlaceholder: "Yeni tuş veya kısayol",
        emptyCaption: "Henüz eşlenen tuş yok. Bir tane ekleyin, ilk alana tıklayıp değiştirmek istediğiniz tuşa basın, ardından ikinci alana tıklayıp neye dönüşeceğine basın.",
        duplicateNote: "Bu tuşun zaten bir kuralı var.",
        pausedNote: "Bu pencere öndeyken eşleme duraklar; böylece bir kural her zaman düzeltilebilir.",
        modifiersNote: "⌘, ⌥, ⌃ veya Caps Lock’u değiştirmek için macOS’in kendi ayarı var: Sistem Ayarları › Klavye › Klavye Kestirmeleri › Niteleyici Tuşlar.",
        openKeyboardSettings: "Klavye Ayarlarını Aç",
        removeButton: "Kaldır",
        visualKeyboard: "Ekran klavyesi"
    )

    static let ru = KeyRemapStrings(
        pageTitle: "Переназначение клавиш",
        hubDescription: "Одна клавиша работает как другая клавиша или сочетание.",
        enableLabel: "Переназначать клавиши",
        enableCaption: "Выберите клавишу и то, чем она должна стать. Исходная клавиша перестаёт делать то, что делала раньше.",
        activeNow: "Переназначение активно",
        addButton: "Добавить клавишу",
        originalPlaceholder: "Какую клавишу изменить",
        newPlaceholder: "Новая клавиша или сочетание",
        emptyCaption: "Пока ни одна клавиша не переназначена. Добавьте правило, нажмите на первое поле и нажмите клавишу, которую хотите изменить, затем нажмите на второе поле и нажмите то, чем она должна стать.",
        duplicateNote: "Для этой клавиши уже есть правило.",
        pausedNote: "Пока это окно на переднем плане, переназначение приостановлено, чтобы правило всегда можно было исправить.",
        modifiersNote: "Чтобы поменять ⌘, ⌥, ⌃ или Caps Lock, в macOS уже есть настройка: «Системные настройки» › «Клавиатура» › «Сочетания клавиш» › «Клавиши модификации».",
        openKeyboardSettings: "Открыть настройки клавиатуры",
        removeButton: "Удалить",
        visualKeyboard: "Экранная клавиатура"
    )

    static let es = KeyRemapStrings(
        pageTitle: "Reasignar teclas",
        hubDescription: "Haz que una tecla actúe como otra tecla o atajo.",
        enableLabel: "Reasignar teclas",
        enableCaption: "Elige una tecla y en qué debe convertirse. La tecla original deja de hacer lo que hacía antes.",
        activeNow: "La reasignación está activa",
        addButton: "Añadir tecla",
        originalPlaceholder: "Tecla a cambiar",
        newPlaceholder: "Nueva tecla o atajo",
        emptyCaption: "Aún no hay teclas reasignadas. Añade una, haz clic en el primer campo y pulsa la tecla que quieres cambiar; luego haz clic en el segundo campo y pulsa en qué debe convertirse.",
        duplicateNote: "Esa tecla ya tiene una regla.",
        pausedNote: "La reasignación se pausa mientras esta ventana está delante, así siempre puedes corregir una regla.",
        modifiersNote: "Para intercambiar ⌘, ⌥, ⌃ o Bloq Mayús, macOS ya lo ofrece: Ajustes del Sistema › Teclado › Funciones rápidas de teclado › Teclas modificadoras.",
        openKeyboardSettings: "Abrir Ajustes de Teclado",
        removeButton: "Eliminar",
        visualKeyboard: "Teclado en pantalla"
    )

    static let sk = KeyRemapStrings(
        pageTitle: "Premapovanie klávesov",
        hubDescription: "Jeden kláves sa správa ako iný kláves alebo skratka.",
        enableLabel: "Premapovať klávesy",
        enableCaption: "Vyberte kláves a to, čím sa má stať. Pôvodný kláves prestane robiť to, čo robil predtým.",
        activeNow: "Premapovanie je aktívne",
        addButton: "Pridať kláves",
        originalPlaceholder: "Kláves na zmenu",
        newPlaceholder: "Nový kláves alebo skratka",
        emptyCaption: "Zatiaľ nie sú premapované žiadne klávesy. Pridajte jeden, kliknite na prvé pole a stlačte kláves, ktorý chcete zmeniť, potom kliknite na druhé pole a stlačte to, čím sa má stať.",
        duplicateNote: "Tento kláves už má pravidlo.",
        pausedNote: "Kým je toto okno vpredu, premapovanie je pozastavené, takže pravidlo sa dá vždy opraviť.",
        modifiersNote: "Na výmenu ⌘, ⌥, ⌃ alebo Caps Locku má macOS vlastné nastavenie: Systémové nastavenia › Klávesnica › Klávesové skratky › Modifikačné klávesy.",
        openKeyboardSettings: "Otvoriť nastavenia klávesnice",
        removeButton: "Odstrániť",
        visualKeyboard: "Klávesnica na obrazovke"
    )

    static let de = KeyRemapStrings(
        pageTitle: "Tasten neu belegen",
        hubDescription: "Lass eine Taste wie eine andere Taste oder einen Kurzbefehl wirken.",
        enableLabel: "Tasten neu belegen",
        enableCaption: "Wähle eine Taste und das, was sie werden soll. Die ursprüngliche Taste macht dann nicht mehr, was sie vorher tat.",
        activeNow: "Neubelegung ist aktiv",
        addButton: "Taste hinzufügen",
        originalPlaceholder: "Zu ändernde Taste",
        newPlaceholder: "Neue Taste oder Kurzbefehl",
        emptyCaption: "Noch keine Tasten neu belegt. Füge eine hinzu, klicke in das erste Feld und drücke die Taste, die du ändern möchtest, dann klicke in das zweite Feld und drücke, was sie werden soll.",
        duplicateNote: "Für diese Taste gibt es bereits eine Regel.",
        pausedNote: "Solange dieses Fenster vorne ist, pausiert die Neubelegung, damit sich eine Regel immer korrigieren lässt.",
        modifiersNote: "Um ⌘, ⌥, ⌃ oder die Feststelltaste zu tauschen, bietet macOS das selbst: Systemeinstellungen › Tastatur › Tastaturkurzbefehle › Sondertasten.",
        openKeyboardSettings: "Tastatureinstellungen öffnen",
        removeButton: "Entfernen",
        visualKeyboard: "Bildschirmtastatur"
    )

    static let fr = KeyRemapStrings(
        pageTitle: "Réaffectation des touches",
        hubDescription: "Faites agir une touche comme une autre touche ou un raccourci.",
        enableLabel: "Réaffecter des touches",
        enableCaption: "Choisissez une touche et ce qu’elle doit devenir. La touche d’origine ne fait plus ce qu’elle faisait avant.",
        activeNow: "La réaffectation est active",
        addButton: "Ajouter une touche",
        originalPlaceholder: "Touche à changer",
        newPlaceholder: "Nouvelle touche ou raccourci",
        emptyCaption: "Aucune touche réaffectée pour l’instant. Ajoutez-en une, cliquez dans le premier champ et appuyez sur la touche à changer, puis cliquez dans le second champ et appuyez sur ce qu’elle doit devenir.",
        duplicateNote: "Cette touche a déjà une règle.",
        pausedNote: "La réaffectation est en pause tant que cette fenêtre est au premier plan, pour qu’une règle puisse toujours être corrigée.",
        modifiersNote: "Pour échanger ⌘, ⌥, ⌃ ou Verr. Maj, macOS le propose déjà : Réglages Système › Clavier › Raccourcis clavier › Touches de modification.",
        openKeyboardSettings: "Ouvrir les réglages du clavier",
        removeButton: "Supprimer",
        visualKeyboard: "Clavier à l’écran"
    )

    static let it = KeyRemapStrings(
        pageTitle: "Rimappatura tasti",
        hubDescription: "Fai agire un tasto come un altro tasto o un’abbreviazione.",
        enableLabel: "Rimappa i tasti",
        enableCaption: "Scegli un tasto e cosa deve diventare. Il tasto originale smette di fare ciò che faceva prima.",
        activeNow: "La rimappatura è attiva",
        addButton: "Aggiungi un tasto",
        originalPlaceholder: "Tasto da cambiare",
        newPlaceholder: "Nuovo tasto o abbreviazione",
        emptyCaption: "Nessun tasto rimappato per ora. Aggiungine uno, fai clic sul primo campo e premi il tasto che vuoi cambiare, poi fai clic sul secondo campo e premi ciò che deve diventare.",
        duplicateNote: "Quel tasto ha già una regola.",
        pausedNote: "La rimappatura si ferma mentre questa finestra è in primo piano, così una regola si può sempre correggere.",
        modifiersNote: "Per scambiare ⌘, ⌥, ⌃ o Bloc Maiusc, macOS lo offre già: Impostazioni di Sistema › Tastiera › Abbreviazioni da tastiera › Tasti modificatori.",
        openKeyboardSettings: "Apri Impostazioni Tastiera",
        removeButton: "Rimuovi",
        visualKeyboard: "Tastiera su schermo"
    )

    static let ja = KeyRemapStrings(
        pageTitle: "キーのリマップ",
        hubDescription: "1つのキーを別のキーやショートカットとして動作させます。",
        enableLabel: "キーをリマップ",
        enableCaption: "キーと、それを何に変えるかを選びます。元のキーは以前の動作をしなくなります。",
        activeNow: "リマップは有効です",
        addButton: "キーを追加",
        originalPlaceholder: "変更するキー",
        newPlaceholder: "新しいキーまたはショートカット",
        emptyCaption: "リマップされたキーはまだありません。追加して最初の欄をクリックし、変更したいキーを押してから、2番目の欄をクリックして変更後のキーを押してください。",
        duplicateNote: "そのキーにはすでにルールがあります。",
        pausedNote: "このウインドウが前面にある間はリマップが一時停止するので、ルールはいつでも修正できます。",
        modifiersNote: "⌘、⌥、⌃、Caps Lock を入れ替えるには macOS の機能を使えます：システム設定 › キーボード › キーボードショートカット › 修飾キー。",
        openKeyboardSettings: "キーボード設定を開く",
        removeButton: "削除",
        visualKeyboard: "オンスクリーンキーボード"
    )

    static let ko = KeyRemapStrings(
        pageTitle: "키 재지정",
        hubDescription: "하나의 키를 다른 키나 단축키처럼 동작하게 합니다.",
        enableLabel: "키 재지정",
        enableCaption: "키와 그 키가 바뀔 대상을 선택하세요. 원래 키는 이전 동작을 하지 않습니다.",
        activeNow: "재지정이 활성화됨",
        addButton: "키 추가",
        originalPlaceholder: "바꿀 키",
        newPlaceholder: "새 키 또는 단축키",
        emptyCaption: "아직 재지정된 키가 없습니다. 하나를 추가하고 첫 번째 칸을 클릭한 뒤 바꾸려는 키를 누르고, 두 번째 칸을 클릭한 뒤 바뀔 키를 누르세요.",
        duplicateNote: "그 키에는 이미 규칙이 있습니다.",
        pausedNote: "이 윈도우가 앞에 있는 동안에는 재지정이 일시 정지되어 규칙을 언제든 고칠 수 있습니다.",
        modifiersNote: "⌘, ⌥, ⌃ 또는 Caps Lock을 바꾸려면 macOS 기능을 사용하세요: 시스템 설정 › 키보드 › 키보드 단축키 › 보조 키.",
        openKeyboardSettings: "키보드 설정 열기",
        removeButton: "제거",
        visualKeyboard: "화면 키보드"
    )

    static let uk = KeyRemapStrings(
        pageTitle: "Перепризначення клавіш",
        hubDescription: "Одна клавіша працює як інша клавіша або скорочення.",
        enableLabel: "Перепризначати клавіші",
        enableCaption: "Виберіть клавішу й те, чим вона має стати. Початкова клавіша перестає робити те, що робила раніше.",
        activeNow: "Перепризначення активне",
        addButton: "Додати клавішу",
        originalPlaceholder: "Яку клавішу змінити",
        newPlaceholder: "Нова клавіша або скорочення",
        emptyCaption: "Поки що жодну клавішу не перепризначено. Додайте правило, клацніть перше поле й натисніть клавішу, яку хочете змінити, потім клацніть друге поле й натисніть те, чим вона має стати.",
        duplicateNote: "Для цієї клавіші вже є правило.",
        pausedNote: "Поки це вікно попереду, перепризначення призупинено, тож правило завжди можна виправити.",
        modifiersNote: "Щоб поміняти ⌘, ⌥, ⌃ або Caps Lock, у macOS уже є параметр: «Системні параметри» › «Клавіатура» › «Клавіатурні скорочення» › «Клавіші-модифікатори».",
        openKeyboardSettings: "Відкрити параметри клавіатури",
        removeButton: "Вилучити",
        visualKeyboard: "Екранна клавіатура"
    )

    static let zhHans = KeyRemapStrings(
        pageTitle: "按键重映射",
        hubDescription: "让一个按键充当另一个按键或快捷键。",
        enableLabel: "重映射按键",
        enableCaption: "选择一个按键以及它要变成什么。原按键不再执行之前的功能。",
        activeNow: "重映射已启用",
        addButton: "添加按键",
        originalPlaceholder: "要更改的按键",
        newPlaceholder: "新按键或快捷键",
        emptyCaption: "尚未重映射任何按键。添加一条，点按第一个栏并按下要更改的按键，然后点按第二个栏并按下它要变成的按键。",
        duplicateNote: "该按键已有规则。",
        pausedNote: "此窗口位于最前时重映射会暂停，因此随时可以修正规则。",
        modifiersNote: "要交换 ⌘、⌥、⌃ 或大写锁定键，macOS 已自带此功能：“系统设置”›“键盘”›“键盘快捷键”›“修饰键”。",
        openKeyboardSettings: "打开键盘设置",
        removeButton: "移除",
        visualKeyboard: "屏幕键盘"
    )

    static let zhTW = KeyRemapStrings(
        pageTitle: "按鍵重新對應",
        hubDescription: "讓一個按鍵充當另一個按鍵或快速鍵。",
        enableLabel: "重新對應按鍵",
        enableCaption: "選擇一個按鍵以及它要變成什麼。原按鍵不再執行之前的功能。",
        activeNow: "重新對應已啟用",
        addButton: "加入按鍵",
        originalPlaceholder: "要更改的按鍵",
        newPlaceholder: "新按鍵或快速鍵",
        emptyCaption: "尚未重新對應任何按鍵。加入一條，按一下第一個欄位並按下要更改的按鍵，然後按一下第二個欄位並按下它要變成的按鍵。",
        duplicateNote: "該按鍵已有規則。",
        pausedNote: "此視窗位於最前方時會暫停重新對應，因此隨時可以修正規則。",
        modifiersNote: "若要交換 ⌘、⌥、⌃ 或大寫鎖定鍵，macOS 已內建此功能：「系統設定」›「鍵盤」›「鍵盤快速鍵」›「變更鍵」。",
        openKeyboardSettings: "打開鍵盤設定",
        removeButton: "移除",
        visualKeyboard: "螢幕鍵盤"
    )

    static let zhHK = KeyRemapStrings(
        pageTitle: "按鍵重新對應",
        hubDescription: "讓一個按鍵充當另一個按鍵或快捷鍵。",
        enableLabel: "重新對應按鍵",
        enableCaption: "選擇一個按鍵以及它要變成甚麼。原按鍵不再執行之前的功能。",
        activeNow: "重新對應已啟用",
        addButton: "加入按鍵",
        originalPlaceholder: "要更改的按鍵",
        newPlaceholder: "新按鍵或快捷鍵",
        emptyCaption: "尚未重新對應任何按鍵。加入一條，按一下第一個欄位並按下要更改的按鍵，然後按一下第二個欄位並按下它要變成的按鍵。",
        duplicateNote: "該按鍵已有規則。",
        pausedNote: "此視窗位於最前方時會暫停重新對應，因此隨時可以修正規則。",
        modifiersNote: "如要交換 ⌘、⌥、⌃ 或大楷鎖定鍵，macOS 已內置此功能：「系統設定」›「鍵盤」›「鍵盤快捷鍵」›「變更鍵」。",
        openKeyboardSettings: "開啟鍵盤設定",
        removeButton: "移除",
        visualKeyboard: "螢幕鍵盤"
    )
}
