// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// The menu bar module list on the Monitor page, and the question asked
/// before the app's own icon leaves the menu bar.
struct MenuBarModuleStrings {
    let addModule: String
    let allAdded: String
    let remove: String
    let emptyBar: String
    let moveUp: String
    let moveDown: String
    let options: String
    let hideIconTitle: String
    let hideIconMessage: String
    let hideIconConfirm: String
    let cancel: String

    static func localized(_ language: AppLanguage) -> MenuBarModuleStrings {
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

    static let enUS = MenuBarModuleStrings(
        addModule: "Add module",
        allAdded: "Every module is on the bar",
        remove: "Remove",
        emptyBar: "Nothing on the menu bar yet. Add a module below.",
        moveUp: "Move up",
        moveDown: "Move down",
        options: "Options",
        hideIconTitle: "Hide the MacUtils icon?",
        hideIconMessage: "Only your modules stay in the menu bar. To open MacUtils again, search for it in Spotlight (⌘ Space) or open it from Applications.",
        hideIconConfirm: "Hide icon",
        cancel: "Cancel"
    )

    static let ptBR = MenuBarModuleStrings(
        addModule: "Adicionar módulo",
        allAdded: "Todos os módulos já estão na barra",
        remove: "Remover",
        emptyBar: "Nada na barra de menus ainda. Adicione um módulo abaixo.",
        moveUp: "Mover para cima",
        moveDown: "Mover para baixo",
        options: "Opções",
        hideIconTitle: "Ocultar o ícone do MacUtils?",
        hideIconMessage: "Só os seus módulos ficam na barra de menus. Para abrir o MacUtils de novo, procure no Spotlight (⌘ Espaço) ou abra pela pasta Aplicativos.",
        hideIconConfirm: "Ocultar ícone",
        cancel: "Cancelar"
    )

    static let tr = MenuBarModuleStrings(
        addModule: "Modül ekle",
        allAdded: "Tüm modüller zaten menü çubuğunda",
        remove: "Kaldır",
        emptyBar: "Menü çubuğunda henüz bir şey yok. Aşağıdan bir modül ekleyin.",
        moveUp: "Yukarı taşı",
        moveDown: "Aşağı taşı",
        options: "Seçenekler",
        hideIconTitle: "MacUtils simgesi gizlensin mi?",
        hideIconMessage: "Menü çubuğunda yalnızca modülleriniz kalır. MacUtils’i yeniden açmak için Spotlight’ta (⌘ Boşluk) arayın veya Uygulamalar klasöründen açın.",
        hideIconConfirm: "Simgeyi gizle",
        cancel: "Vazgeç"
    )

    static let ru = MenuBarModuleStrings(
        addModule: "Добавить модуль",
        allAdded: "Все модули уже в строке меню",
        remove: "Убрать",
        emptyBar: "В строке меню пока ничего нет. Добавьте модуль ниже.",
        moveUp: "Выше",
        moveDown: "Ниже",
        options: "Параметры",
        hideIconTitle: "Скрыть значок MacUtils?",
        hideIconMessage: "В строке меню останутся только ваши модули. Чтобы снова открыть MacUtils, найдите его в Spotlight (⌘ Пробел) или откройте из папки «Программы».",
        hideIconConfirm: "Скрыть значок",
        cancel: "Отменить"
    )

    static let es = MenuBarModuleStrings(
        addModule: "Añadir módulo",
        allAdded: "Todos los módulos ya están en la barra",
        remove: "Quitar",
        emptyBar: "Aún no hay nada en la barra de menús. Añade un módulo abajo.",
        moveUp: "Subir",
        moveDown: "Bajar",
        options: "Opciones",
        hideIconTitle: "¿Ocultar el icono de MacUtils?",
        hideIconMessage: "Solo tus módulos quedan en la barra de menús. Para volver a abrir MacUtils, búscalo en Spotlight (⌘ Espacio) o ábrelo desde Aplicaciones.",
        hideIconConfirm: "Ocultar icono",
        cancel: "Cancelar"
    )

    static let sk = MenuBarModuleStrings(
        addModule: "Pridať modul",
        allAdded: "Všetky moduly už sú v lište",
        remove: "Odstrániť",
        emptyBar: "Na lište menu zatiaľ nič nie je. Pridajte modul nižšie.",
        moveUp: "Posunúť vyššie",
        moveDown: "Posunúť nižšie",
        options: "Možnosti",
        hideIconTitle: "Skryť ikonu MacUtils?",
        hideIconMessage: "Na lište menu zostanú len vaše moduly. Ak chcete MacUtils znova otvoriť, vyhľadajte ho v Spotlighte (⌘ Medzerník) alebo ho otvorte z priečinka Aplikácie.",
        hideIconConfirm: "Skryť ikonu",
        cancel: "Zrušiť"
    )

    static let de = MenuBarModuleStrings(
        addModule: "Modul hinzufügen",
        allAdded: "Alle Module sind bereits in der Leiste",
        remove: "Entfernen",
        emptyBar: "Noch nichts in der Menüleiste. Füge unten ein Modul hinzu.",
        moveUp: "Nach oben",
        moveDown: "Nach unten",
        options: "Optionen",
        hideIconTitle: "MacUtils-Symbol ausblenden?",
        hideIconMessage: "Nur deine Module bleiben in der Menüleiste. Um MacUtils wieder zu öffnen, suche es in Spotlight (⌘ Leertaste) oder öffne es im Ordner „Programme“.",
        hideIconConfirm: "Symbol ausblenden",
        cancel: "Abbrechen"
    )

    static let fr = MenuBarModuleStrings(
        addModule: "Ajouter un module",
        allAdded: "Tous les modules sont déjà dans la barre",
        remove: "Retirer",
        emptyBar: "Rien dans la barre des menus pour l’instant. Ajoutez un module ci-dessous.",
        moveUp: "Monter",
        moveDown: "Descendre",
        options: "Options",
        hideIconTitle: "Masquer l’icône de MacUtils\u{00A0}?",
        hideIconMessage: "Seuls vos modules restent dans la barre des menus. Pour rouvrir MacUtils, cherchez-le dans Spotlight (⌘ Espace) ou ouvrez-le depuis Applications.",
        hideIconConfirm: "Masquer l’icône",
        cancel: "Annuler"
    )

    static let it = MenuBarModuleStrings(
        addModule: "Aggiungi modulo",
        allAdded: "Tutti i moduli sono già nella barra",
        remove: "Rimuovi",
        emptyBar: "Ancora niente nella barra dei menu. Aggiungi un modulo qui sotto.",
        moveUp: "Sposta su",
        moveDown: "Sposta giù",
        options: "Opzioni",
        hideIconTitle: "Nascondere l’icona di MacUtils?",
        hideIconMessage: "Nella barra dei menu restano solo i tuoi moduli. Per riaprire MacUtils, cercalo in Spotlight (⌘ Spazio) o aprilo da Applicazioni.",
        hideIconConfirm: "Nascondi icona",
        cancel: "Annulla"
    )

    static let ja = MenuBarModuleStrings(
        addModule: "モジュールを追加",
        allAdded: "すべてのモジュールがメニューバーにあります",
        remove: "取り除く",
        emptyBar: "メニューバーにはまだ何もありません。下からモジュールを追加してください。",
        moveUp: "上へ移動",
        moveDown: "下へ移動",
        options: "オプション",
        hideIconTitle: "MacUtilsのアイコンを隠しますか？",
        hideIconMessage: "メニューバーには選んだモジュールだけが残ります。MacUtilsをもう一度開くには、Spotlight（⌘スペース）で検索するか、アプリケーションフォルダから開いてください。",
        hideIconConfirm: "アイコンを隠す",
        cancel: "キャンセル"
    )

    static let ko = MenuBarModuleStrings(
        addModule: "모듈 추가",
        allAdded: "모든 모듈이 이미 메뉴 막대에 있습니다",
        remove: "제거",
        emptyBar: "아직 메뉴 막대에 아무것도 없습니다. 아래에서 모듈을 추가하세요.",
        moveUp: "위로 이동",
        moveDown: "아래로 이동",
        options: "옵션",
        hideIconTitle: "MacUtils 아이콘을 숨길까요?",
        hideIconMessage: "메뉴 막대에는 선택한 모듈만 남습니다. MacUtils를 다시 열려면 Spotlight(⌘ 스페이스)에서 검색하거나 응용 프로그램 폴더에서 여세요.",
        hideIconConfirm: "아이콘 숨기기",
        cancel: "취소"
    )

    static let uk = MenuBarModuleStrings(
        addModule: "Додати модуль",
        allAdded: "Усі модулі вже в рядку меню",
        remove: "Прибрати",
        emptyBar: "У рядку меню поки нічого немає. Додайте модуль нижче.",
        moveUp: "Вище",
        moveDown: "Нижче",
        options: "Параметри",
        hideIconTitle: "Сховати значок MacUtils?",
        hideIconMessage: "У рядку меню залишаться лише ваші модулі. Щоб знову відкрити MacUtils, знайдіть його в Spotlight (⌘ Пробіл) або відкрийте з папки «Програми».",
        hideIconConfirm: "Сховати значок",
        cancel: "Скасувати"
    )

    static let zhHans = MenuBarModuleStrings(
        addModule: "添加模块",
        allAdded: "所有模块都已在菜单栏中",
        remove: "移除",
        emptyBar: "菜单栏中还没有内容。请在下方添加模块。",
        moveUp: "上移",
        moveDown: "下移",
        options: "选项",
        hideIconTitle: "隐藏 MacUtils 图标？",
        hideIconMessage: "菜单栏中只保留你的模块。要再次打开 MacUtils，请在聚焦搜索（⌘ 空格）中搜索，或从“应用程序”文件夹打开。",
        hideIconConfirm: "隐藏图标",
        cancel: "取消"
    )

    static let zhTW = MenuBarModuleStrings(
        addModule: "加入模組",
        allAdded: "所有模組都已在選單列中",
        remove: "移除",
        emptyBar: "選單列中還沒有內容。請在下方加入模組。",
        moveUp: "上移",
        moveDown: "下移",
        options: "選項",
        hideIconTitle: "隱藏 MacUtils 圖示？",
        hideIconMessage: "選單列只會保留你的模組。若要再次打開 MacUtils，請在 Spotlight（⌘ 空白鍵）中搜尋，或從「應用程式」檔案夾打開。",
        hideIconConfirm: "隱藏圖示",
        cancel: "取消"
    )

    static let zhHK = zhTW
}
