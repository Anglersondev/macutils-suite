// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint
// Modifications Copyright (C) 2026 Anglerson

struct WindowEdgeSnapRestoreStrings {
    let title: String
    let caption: String

    static func localized(_ language: AppLanguage) -> WindowEdgeSnapRestoreStrings {
        switch language {
        case .enUS: return .init(title: "Restore size when dragging a snapped window away", caption: "Drag a snapped window out of its place and it returns to the size it had before snapping, with the pointer kept at the same spot on its title bar. Apps listed under Ignore apps are skipped.")
        case .nl: return .init(title: "Herstel grootte bij wegslepen van een uitgelijnd venster", caption: "Sleep een uitgelijnd venster van zijn plek om de grootte van vóór het uitlijnen te herstellen. De aanwijzer blijft op dezelfde plek op de titelbalk. Apps in de lijst ‘Negeer apps’ worden overgeslagen.")
        case .ptBR: return .init(title: "Restaurar o tamanho ao arrastar uma janela encaixada", caption: "Ao arrastar uma janela encaixada para fora do lugar, ela volta ao tamanho que tinha antes de encaixar, com o ponteiro na mesma posição da barra de título. Apps listados em Ignorar apps são ignorados.")
        case .tr: return .init(title: "Yerleştirilmiş pencere sürüklenince boyutu geri yükle", caption: "Yerleştirilmiş bir pencereyi yerinden sürüklediğinizde, yerleştirilmeden önceki boyutuna döner ve imleç başlık çubuğundaki aynı noktada kalır. Yoksayılacak uygulamalar bölümündeki uygulamalar atlanır.")
        case .ru: return .init(title: "Возвращать размер при вытягивании привязанного окна", caption: "Если вытянуть привязанное окно из его места, оно вернётся к размеру, который был до привязки, а указатель останется в той же точке заголовка. Приложения из раздела «Игнорируемые приложения» пропускаются.")
        case .es: return .init(title: "Restaurar el tamaño al arrastrar una ventana ajustada", caption: "Al arrastrar una ventana ajustada fuera de su sitio, vuelve al tamaño que tenía antes de ajustarse y el puntero se mantiene en el mismo punto de la barra de título. Se omiten las apps de la lista Ignorar apps.")
        case .sk: return .init(title: "Obnoviť veľkosť pri odtiahnutí pritiahnutého okna", caption: "Keď pritiahnuté okno odtiahnete z jeho miesta, vráti sa na veľkosť, akú malo pred pritiahnutím, a ukazovateľ zostane na rovnakom mieste záhlavia. Aplikácie v sekcii Ignorované aplikácie sa preskakujú.")
        case .cs: return .init(title: "Obnovit velikost při odtažení přichyceného okna", caption: "Když přichycené okno odtáhnete z jeho místa, vrátí se na velikost, jakou mělo před přichycením, a ukazatel zůstane na stejném místě záhlaví. Aplikace v sekci Ignorované aplikace se přeskakují.")
        case .de: return .init(title: "Größe beim Wegziehen eines eingerasteten Fensters wiederherstellen", caption: "Ziehst du ein eingerastetes Fenster von seinem Platz weg, erhält es die Größe zurück, die es vor dem Einrasten hatte, und der Zeiger bleibt an derselben Stelle der Titelleiste. Apps unter „Apps ignorieren“ bleiben außen vor.")
        case .fr: return .init(title: "Restaurer la taille en éloignant une fenêtre ancrée", caption: "Quand vous faites glisser une fenêtre ancrée hors de sa place, elle retrouve la taille qu’elle avait avant l’ancrage, et le pointeur reste au même endroit de la barre de titre. Les apps de la liste « Apps à ignorer » sont exclues.")
        case .it: return .init(title: "Ripristina la dimensione trascinando via una finestra allineata", caption: "Se trascini una finestra allineata fuori dal suo posto, torna alla dimensione che aveva prima dell’allineamento e il puntatore resta nello stesso punto della barra del titolo. Le app nell’elenco «Ignora app» vengono saltate.")
        case .ja: return .init(title: "スナップしたウインドウを引き離すと元のサイズに戻す", caption: "スナップしたウインドウをその位置からドラッグして離すと、スナップ前のサイズに戻り、ポインタはタイトルバー上の同じ位置に保たれます。「無視するApp」に入っているAppは対象外です。")
        case .ko: return .init(title: "맞춘 윈도우를 끌어내면 원래 크기로 복원", caption: "맞춰진 윈도우를 제자리에서 끌어내면 맞추기 전의 크기로 돌아가고, 포인터는 제목 막대의 같은 위치에 유지됩니다. 무시할 앱에 있는 앱은 건너뜁니다.")
        case .zhHans: return .init(title: "拖离贴靠的窗口时恢复原来大小", caption: "将贴靠的窗口拖离原位时，窗口会恢复为贴靠前的大小，指针保持在标题栏的同一位置。“忽略的 App”中的 App 不受影响。")
        case .zhTW: return .init(title: "拖離貼齊的視窗時還原原本大小", caption: "將貼齊的視窗拖離原位時，視窗會還原為貼齊前的大小，指標保持在標題列的同一位置。「忽略的 App」中的 App 不受影響。")
        case .zhHK: return .init(title: "拖離貼齊的視窗時還原原本大小", caption: "將貼齊的視窗拖離原位時，視窗會還原為貼齊前的大小，指標保持在標題列的同一位置。「忽略的 App」中的 App 不受影響。")
        case .uk: return .init(title: "Повертати розмір, коли витягуєте прикріплене вікно", caption: "Якщо витягти прикріплене вікно з його місця, воно повернеться до розміру, який мало до прикріплення, а вказівник залишиться в тій самій точці заголовка. Програми з розділу «Ігноровані програми» пропускаються.")
        case .ca: return .init(title: "Restaura la mida en arrossegar una finestra ancorada", caption: "Si arrossegues una finestra ancorada per treure-la de la seva posició, torna a la mida que tenia abans d’ancorar-la, i el punter es manté al mateix lloc de la barra de títol. No s’aplica a les apps de la llista “Apps ignorades”.")
        }
    }
}


struct WindowTilingSourceStrings {
    let title: String
    let off: String

    static func quickActionsTip(_ language: AppLanguage) -> String {
        switch language {
        case .enUS: return "Switch to the window you want to arrange, then return here and choose a position."
        case .ptBR: return "Passe pela janela que quer organizar, volte aqui e escolha uma posição."
        case .tr: return "Düzenlemek istediğiniz pencereye geçin, sonra buraya dönüp bir konum seçin."
        case .ru: return "Откройте нужное окно, затем вернитесь сюда и выберите положение."
        case .es: return "Ve a la ventana que quieres organizar, vuelve aquí y elige una posición."
        case .sk: return "Prejdite na okno, ktoré chcete usporiadať, potom sa sem vráťte a vyberte polohu."
        case .de: return "Wechsle zum gewünschten Fenster, kehre hierher zurück und wähle eine Position."
        case .fr: return "Passez à la fenêtre à organiser, revenez ici et choisissez une position."
        case .it: return "Passa alla finestra da organizzare, poi torna qui e scegli una posizione."
        case .ja: return "整列したいウインドウに切り替えてから、ここに戻って配置を選びます。"
        case .ko: return "정렬할 윈도우로 전환한 다음 여기로 돌아와 위치를 선택하세요."
        case .uk: return "Перейдіть до потрібного вікна, потім поверніться сюди й виберіть положення."
        case .zhHans: return "先切换到要排列的窗口，再回到这里选择位置。"
        case .zhTW, .zhHK: return "先切換到要排列的視窗，再回到這裡選擇位置。"
        case .nl: return "Ga naar het venster dat je wilt ordenen, kom dan hier terug en kies een positie."
        case .cs: return "Přepněte na okno, které chcete uspořádat, pak se sem vraťte a vyberte polohu."
        case .ca: return "Ves a la finestra que vols organitzar, torna aquí i tria una posició."
        }
    }

    static func localized(_ language: AppLanguage) -> Self {
        switch language {
        case .enUS: return Self(title: "Snap when dragging", off: "Off")
        case .ptBR: return Self(title: "Encaixe ao arrastar", off: "Desligado")
        case .tr: return Self(title: "Sürüklerken yerleştir", off: "Kapalı")
        case .ru: return Self(title: "Привязка при перетаскивании", off: "Выкл.")
        case .es: return Self(title: "Ajuste al arrastrar", off: "Desactivado")
        case .sk: return Self(title: "Prichytiť pri ťahaní", off: "Vypnuté")
        case .de: return Self(title: "Beim Ziehen einrasten", off: "Aus")
        case .fr: return Self(title: "Ancrage par glisser", off: "Désactivé")
        case .it: return Self(title: "Affianca trascinando", off: "Disattivo")
        case .ja: return Self(title: "ドラッグで整列", off: "オフ")
        case .ko: return Self(title: "드래그하여 맞추기", off: "끔")
        case .uk: return Self(title: "Прив’язування перетягуванням", off: "Вимкнено")
        case .zhHans: return Self(title: "拖移时贴靠", off: "关闭")
        case .zhTW, .zhHK: return Self(title: "拖移時貼齊", off: "關閉")
        case .nl: return Self(title: "Uitlijnen bij slepen", off: "Uit")
        case .cs: return Self(title: "Přichytit při tažení", off: "Vypnuto")
        case .ca: return Self(title: "Ancora en arrossegar", off: "Desactivat")
        }
    }
}
