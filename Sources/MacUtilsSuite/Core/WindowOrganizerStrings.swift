// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// The window organizer: moving windows on a map of the display, arranging them all at once, and saved layouts.
struct WindowOrganizerStrings {
    let title: String
    let hint: String
    let empty: String
    let refresh: String
    let display: String
    let windowList: String
    let arrange: String
    let grid: String
    let columns: String
    let cascade: String
    let gridHelp: String
    let columnsHelp: String
    let cascadeHelp: String
    let undo: String
    let layouts: String
    let saveLayout: String
    let layoutName: String
    let layoutDefaultName: String
    let save: String
    let apply: String
    let delete: String
    let layoutsEmpty: String
    let layoutApplied: String
    let missionControlNote: String

    static func localized(_ language: AppLanguage) -> WindowOrganizerStrings {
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

    static let enUS = WindowOrganizerStrings(
        title: "Window Organizer",
        hint: "Drag a window to move it. Drag its colored corner to resize it.",
        empty: "No windows on this display.",
        refresh: "Refresh windows",
        display: "Display",
        windowList: "Windows",
        arrange: "Arrange all",
        grid: "Grid",
        columns: "Side by side",
        cascade: "Cascade",
        gridHelp: "Every window on this display at the same size, in a grid",
        columnsHelp: "Every window on this display in columns, side by side",
        cascadeHelp: "Windows stacked in steps, every title bar in view",
        undo: "Undo",
        layouts: "Saved layouts",
        saveLayout: "Save current layout",
        layoutName: "Layout name",
        layoutDefaultName: "Layout %d",
        save: "Save",
        apply: "Apply",
        delete: "Delete",
        layoutsEmpty: "Save how your windows are now and bring them back with one click.",
        layoutApplied: "%1$d of %2$d windows are back in place.",
        missionControlNote: "macOS doesn’t let other apps change how Mission Control arranges windows. To keep things tidy, use Arrange all or apply a saved layout whenever you like."
    )

    static let ptBR = WindowOrganizerStrings(
        title: "Organizar janelas",
        hint: "Arraste uma janela para mover. Puxe o canto colorido para mudar o tamanho.",
        empty: "Nenhuma janela nesta tela.",
        refresh: "Atualizar janelas",
        display: "Tela",
        windowList: "Janelas",
        arrange: "Arrumar tudo",
        grid: "Grade",
        columns: "Lado a lado",
        cascade: "Cascata",
        gridHelp: "Todas as janelas desta tela do mesmo tamanho, em grade",
        columnsHelp: "Todas as janelas desta tela em colunas, uma ao lado da outra",
        cascadeHelp: "Janelas em escada, com todos os títulos à vista",
        undo: "Desfazer",
        layouts: "Layouts salvos",
        saveLayout: "Salvar layout atual",
        layoutName: "Nome do layout",
        layoutDefaultName: "Layout %d",
        save: "Salvar",
        apply: "Aplicar",
        delete: "Apagar",
        layoutsEmpty: "Salve como as janelas estão agora e volte a esse jeito com um clique.",
        layoutApplied: "%1$d de %2$d janelas voltaram ao lugar.",
        missionControlNote: "O macOS não deixa outros apps mudarem a arrumação do Mission Control. Para manter tudo em ordem, use Arrumar tudo ou aplique um layout salvo quando quiser."
    )

    static let tr = WindowOrganizerStrings(
        title: "Pencere Düzenleyici",
        hint: "Taşımak için bir pencereyi sürükleyin. Boyutunu değiştirmek için renkli köşesini sürükleyin.",
        empty: "Bu ekranda pencere yok.",
        refresh: "Pencereleri yenile",
        display: "Ekran",
        windowList: "Pencereler",
        arrange: "Tümünü düzenle",
        grid: "Izgara",
        columns: "Yan yana",
        cascade: "Basamaklı",
        gridHelp: "Bu ekrandaki tüm pencereler aynı boyutta, ızgara düzeninde",
        columnsHelp: "Bu ekrandaki tüm pencereler yan yana sütunlarda",
        cascadeHelp: "Pencereler basamak basamak, tüm başlık çubukları görünür",
        undo: "Geri al",
        layouts: "Kayıtlı düzenler",
        saveLayout: "Geçerli düzeni kaydet",
        layoutName: "Düzen adı",
        layoutDefaultName: "Düzen %d",
        save: "Kaydet",
        apply: "Uygula",
        delete: "Sil",
        layoutsEmpty: "Pencerelerin şu anki düzenini kaydedin ve tek tıkla geri getirin.",
        layoutApplied: "%2$d pencereden %1$d tanesi yerine döndü.",
        missionControlNote: "macOS, başka uygulamaların Mission Control düzenini değiştirmesine izin vermez. Her şeyi düzenli tutmak için Tümünü düzenle’yi kullanın veya istediğiniz zaman kayıtlı bir düzeni uygulayın."
    )

    static let ru = WindowOrganizerStrings(
        title: "Организатор окон",
        hint: "Перетащите окно, чтобы переместить его. Потяните за цветной угол, чтобы изменить размер.",
        empty: "На этом экране нет окон.",
        refresh: "Обновить список окон",
        display: "Экран",
        windowList: "Окна",
        arrange: "Упорядочить все",
        grid: "Сетка",
        columns: "Рядом",
        cascade: "Каскадом",
        gridHelp: "Все окна этого экрана одного размера, сеткой",
        columnsHelp: "Все окна этого экрана в колонках, рядом друг с другом",
        cascadeHelp: "Окна лесенкой, все заголовки на виду",
        undo: "Отменить",
        layouts: "Сохранённые раскладки",
        saveLayout: "Сохранить текущую раскладку",
        layoutName: "Название раскладки",
        layoutDefaultName: "Раскладка %d",
        save: "Сохранить",
        apply: "Применить",
        delete: "Удалить",
        layoutsEmpty: "Сохраните текущее расположение окон и возвращайте его одним щелчком.",
        layoutApplied: "На место вернулись окна: %1$d из %2$d.",
        missionControlNote: "macOS не позволяет другим приложениям менять порядок окон в Mission Control. Чтобы всё было аккуратно, используйте «Упорядочить все» или применяйте сохранённую раскладку, когда нужно."
    )

    static let es = WindowOrganizerStrings(
        title: "Organizar ventanas",
        hint: "Arrastra una ventana para moverla. Tira de su esquina de color para cambiar el tamaño.",
        empty: "No hay ventanas en esta pantalla.",
        refresh: "Actualizar ventanas",
        display: "Pantalla",
        windowList: "Ventanas",
        arrange: "Ordenar todo",
        grid: "Cuadrícula",
        columns: "Lado a lado",
        cascade: "Cascada",
        gridHelp: "Todas las ventanas de esta pantalla del mismo tamaño, en cuadrícula",
        columnsHelp: "Todas las ventanas de esta pantalla en columnas, una junto a otra",
        cascadeHelp: "Ventanas escalonadas, con todos los títulos a la vista",
        undo: "Deshacer",
        layouts: "Disposiciones guardadas",
        saveLayout: "Guardar disposición actual",
        layoutName: "Nombre de la disposición",
        layoutDefaultName: "Disposición %d",
        save: "Guardar",
        apply: "Aplicar",
        delete: "Eliminar",
        layoutsEmpty: "Guarda cómo están tus ventanas ahora y recupéralas con un clic.",
        layoutApplied: "%1$d de %2$d ventanas volvieron a su sitio.",
        missionControlNote: "macOS no deja que otras apps cambien cómo Mission Control ordena las ventanas. Para tenerlo todo en orden, usa Ordenar todo o aplica una disposición guardada cuando quieras."
    )

    static let sk = WindowOrganizerStrings(
        title: "Usporiadanie okien",
        hint: "Okno presuniete potiahnutím. Veľkosť zmeníte potiahnutím farebného rohu.",
        empty: "Na tejto obrazovke nie sú žiadne okná.",
        refresh: "Obnoviť okná",
        display: "Obrazovka",
        windowList: "Okná",
        arrange: "Usporiadať všetko",
        grid: "Mriežka",
        columns: "Vedľa seba",
        cascade: "Kaskáda",
        gridHelp: "Všetky okná na tejto obrazovke v rovnakej veľkosti, v mriežke",
        columnsHelp: "Všetky okná na tejto obrazovke v stĺpcoch vedľa seba",
        cascadeHelp: "Okná v schodíkoch, všetky záhlavia sú viditeľné",
        undo: "Späť",
        layouts: "Uložené rozloženia",
        saveLayout: "Uložiť aktuálne rozloženie",
        layoutName: "Názov rozloženia",
        layoutDefaultName: "Rozloženie %d",
        save: "Uložiť",
        apply: "Použiť",
        delete: "Vymazať",
        layoutsEmpty: "Uložte, ako sú okná rozložené teraz, a vráťte ich tam jedným kliknutím.",
        layoutApplied: "Na miesto sa vrátilo %1$d z %2$d okien.",
        missionControlNote: "macOS nedovoľuje iným aplikáciám meniť, ako Mission Control usporadúva okná. Ak chcete mať poriadok, použite Usporiadať všetko alebo kedykoľvek použite uložené rozloženie."
    )

    static let de = WindowOrganizerStrings(
        title: "Fenster ordnen",
        hint: "Zieh ein Fenster, um es zu bewegen. Zieh an der farbigen Ecke, um die Größe zu ändern.",
        empty: "Auf diesem Bildschirm sind keine Fenster.",
        refresh: "Fenster aktualisieren",
        display: "Bildschirm",
        windowList: "Fenster",
        arrange: "Alle anordnen",
        grid: "Raster",
        columns: "Nebeneinander",
        cascade: "Überlappend",
        gridHelp: "Alle Fenster dieses Bildschirms gleich groß im Raster",
        columnsHelp: "Alle Fenster dieses Bildschirms in Spalten nebeneinander",
        cascadeHelp: "Fenster gestaffelt, jede Titelleiste sichtbar",
        undo: "Widerrufen",
        layouts: "Gesicherte Anordnungen",
        saveLayout: "Aktuelle Anordnung sichern",
        layoutName: "Name der Anordnung",
        layoutDefaultName: "Anordnung %d",
        save: "Sichern",
        apply: "Anwenden",
        delete: "Löschen",
        layoutsEmpty: "Sichere, wie deine Fenster jetzt liegen, und hol sie mit einem Klick zurück.",
        layoutApplied: "%1$d von %2$d Fenstern sind wieder an ihrem Platz.",
        missionControlNote: "macOS lässt andere Apps nicht ändern, wie Mission Control Fenster anordnet. Für Ordnung nutze „Alle anordnen“ oder wende jederzeit eine gesicherte Anordnung an."
    )

    static let fr = WindowOrganizerStrings(
        title: "Organiser les fenêtres",
        hint: "Faites glisser une fenêtre pour la déplacer. Tirez son coin coloré pour la redimensionner.",
        empty: "Aucune fenêtre sur cet écran.",
        refresh: "Actualiser les fenêtres",
        display: "Écran",
        windowList: "Fenêtres",
        arrange: "Tout organiser",
        grid: "Grille",
        columns: "Côte à côte",
        cascade: "En cascade",
        gridHelp: "Toutes les fenêtres de cet écran à la même taille, en grille",
        columnsHelp: "Toutes les fenêtres de cet écran en colonnes, côte à côte",
        cascadeHelp: "Fenêtres en escalier, chaque barre de titre visible",
        undo: "Annuler",
        layouts: "Dispositions enregistrées",
        saveLayout: "Enregistrer la disposition actuelle",
        layoutName: "Nom de la disposition",
        layoutDefaultName: "Disposition %d",
        save: "Enregistrer",
        apply: "Appliquer",
        delete: "Supprimer",
        layoutsEmpty: "Enregistrez la position actuelle de vos fenêtres et retrouvez-la en un clic.",
        layoutApplied: "%1$d fenêtres sur %2$d ont repris leur place.",
        missionControlNote: "macOS ne permet pas aux autres apps de changer la façon dont Mission Control dispose les fenêtres. Pour garder de l’ordre, utilisez Tout organiser ou appliquez une disposition enregistrée quand vous voulez."
    )

    static let it = WindowOrganizerStrings(
        title: "Organizza finestre",
        hint: "Trascina una finestra per spostarla. Trascina l’angolo colorato per ridimensionarla.",
        empty: "Nessuna finestra su questo schermo.",
        refresh: "Aggiorna finestre",
        display: "Schermo",
        windowList: "Finestre",
        arrange: "Ordina tutto",
        grid: "Griglia",
        columns: "Affiancate",
        cascade: "A cascata",
        gridHelp: "Tutte le finestre di questo schermo della stessa dimensione, in griglia",
        columnsHelp: "Tutte le finestre di questo schermo in colonne, una accanto all’altra",
        cascadeHelp: "Finestre a scalini, con ogni barra del titolo visibile",
        undo: "Annulla",
        layouts: "Disposizioni salvate",
        saveLayout: "Salva disposizione attuale",
        layoutName: "Nome della disposizione",
        layoutDefaultName: "Disposizione %d",
        save: "Salva",
        apply: "Applica",
        delete: "Elimina",
        layoutsEmpty: "Salva come sono ora le finestre e riportale così con un clic.",
        layoutApplied: "%1$d finestre su %2$d sono tornate al loro posto.",
        missionControlNote: "macOS non permette ad altre app di cambiare come Mission Control dispone le finestre. Per tenere tutto in ordine, usa Ordina tutto o applica una disposizione salvata quando vuoi."
    )

    static let ja = WindowOrganizerStrings(
        title: "ウインドウを整理",
        hint: "ウインドウをドラッグすると移動します。色の付いた角をドラッグするとサイズを変えられます。",
        empty: "このディスプレイにウインドウはありません。",
        refresh: "ウインドウを更新",
        display: "ディスプレイ",
        windowList: "ウインドウ",
        arrange: "すべて整列",
        grid: "グリッド",
        columns: "横に並べる",
        cascade: "重ねて表示",
        gridHelp: "このディスプレイのすべてのウインドウを同じサイズでグリッドに並べます",
        columnsHelp: "このディスプレイのすべてのウインドウを列にして横に並べます",
        cascadeHelp: "ウインドウを階段状に重ね、すべてのタイトルバーを見えるようにします",
        undo: "取り消す",
        layouts: "保存したレイアウト",
        saveLayout: "現在のレイアウトを保存",
        layoutName: "レイアウト名",
        layoutDefaultName: "レイアウト%d",
        save: "保存",
        apply: "適用",
        delete: "削除",
        layoutsEmpty: "今のウインドウの配置を保存して、ワンクリックで元に戻せます。",
        layoutApplied: "%2$d個中%1$d個のウインドウを元の位置に戻しました。",
        missionControlNote: "macOSでは、ほかのAppがMission Controlのウインドウの並び方を変えることはできません。整理しておくには「すべて整列」を使うか、保存したレイアウトをいつでも適用してください。"
    )

    static let ko = WindowOrganizerStrings(
        title: "윈도우 정리",
        hint: "윈도우를 드래그해 옮기세요. 색이 있는 모서리를 드래그하면 크기가 바뀝니다.",
        empty: "이 디스플레이에 윈도우가 없습니다.",
        refresh: "윈도우 새로 고침",
        display: "디스플레이",
        windowList: "윈도우",
        arrange: "모두 정렬",
        grid: "격자",
        columns: "나란히",
        cascade: "계단식",
        gridHelp: "이 디스플레이의 모든 윈도우를 같은 크기로 격자에 배치합니다",
        columnsHelp: "이 디스플레이의 모든 윈도우를 열로 나란히 배치합니다",
        cascadeHelp: "윈도우를 계단식으로 겹쳐 모든 제목 막대가 보이게 합니다",
        undo: "실행 취소",
        layouts: "저장된 레이아웃",
        saveLayout: "현재 레이아웃 저장",
        layoutName: "레이아웃 이름",
        layoutDefaultName: "레이아웃 %d",
        save: "저장",
        apply: "적용",
        delete: "삭제",
        layoutsEmpty: "지금 윈도우 배치를 저장하고 클릭 한 번으로 되돌리세요.",
        layoutApplied: "윈도우 %2$d개 중 %1$d개가 제자리로 돌아왔습니다.",
        missionControlNote: "macOS에서는 다른 앱이 Mission Control의 윈도우 배치를 바꿀 수 없습니다. 깔끔하게 유지하려면 모두 정렬을 쓰거나 저장된 레이아웃을 언제든 적용하세요."
    )

    static let uk = WindowOrganizerStrings(
        title: "Упорядкування вікон",
        hint: "Перетягніть вікно, щоб перемістити його. Потягніть за кольоровий кут, щоб змінити розмір.",
        empty: "На цьому екрані немає вікон.",
        refresh: "Оновити список вікон",
        display: "Екран",
        windowList: "Вікна",
        arrange: "Упорядкувати все",
        grid: "Сітка",
        columns: "Поруч",
        cascade: "Каскадом",
        gridHelp: "Усі вікна цього екрана однакового розміру, сіткою",
        columnsHelp: "Усі вікна цього екрана в колонках, поруч одне з одним",
        cascadeHelp: "Вікна сходинками, усі заголовки на виду",
        undo: "Скасувати",
        layouts: "Збережені розкладки",
        saveLayout: "Зберегти поточну розкладку",
        layoutName: "Назва розкладки",
        layoutDefaultName: "Розкладка %d",
        save: "Зберегти",
        apply: "Застосувати",
        delete: "Видалити",
        layoutsEmpty: "Збережіть поточне розташування вікон і повертайте його одним клацанням.",
        layoutApplied: "На місце повернулося вікон: %1$d з %2$d.",
        missionControlNote: "macOS не дозволяє іншим програмам змінювати, як Mission Control розташовує вікна. Щоб усе було впорядковано, скористайтеся «Упорядкувати все» або застосуйте збережену розкладку будь-коли."
    )

    static let zhHans = WindowOrganizerStrings(
        title: "整理窗口",
        hint: "拖移窗口即可移动。拖移彩色角落即可调整大小。",
        empty: "此显示器上没有窗口。",
        refresh: "刷新窗口",
        display: "显示器",
        windowList: "窗口",
        arrange: "全部排列",
        grid: "网格",
        columns: "并排",
        cascade: "层叠",
        gridHelp: "将此显示器上的所有窗口以相同大小排成网格",
        columnsHelp: "将此显示器上的所有窗口分列并排",
        cascadeHelp: "窗口阶梯式层叠，每个标题栏都可见",
        undo: "撤销",
        layouts: "已存储的布局",
        saveLayout: "存储当前布局",
        layoutName: "布局名称",
        layoutDefaultName: "布局 %d",
        save: "存储",
        apply: "应用",
        delete: "删除",
        layoutsEmpty: "存储窗口现在的位置，一键即可恢复。",
        layoutApplied: "%2$d 个窗口中有 %1$d 个已回到原位。",
        missionControlNote: "macOS 不允许其他 App 更改调度中心排列窗口的方式。要保持整齐，请使用“全部排列”，或随时应用已存储的布局。"
    )

    static let zhTW = WindowOrganizerStrings(
        title: "整理視窗",
        hint: "拖移視窗即可移動。拖移彩色角落即可調整大小。",
        empty: "此顯示器上沒有視窗。",
        refresh: "重新整理視窗",
        display: "顯示器",
        windowList: "視窗",
        arrange: "全部排列",
        grid: "格狀",
        columns: "並排",
        cascade: "層疊",
        gridHelp: "將此顯示器上的所有視窗以相同大小排成格狀",
        columnsHelp: "將此顯示器上的所有視窗分欄並排",
        cascadeHelp: "視窗階梯式層疊，每個標題列都看得到",
        undo: "還原",
        layouts: "已儲存的佈局",
        saveLayout: "儲存目前佈局",
        layoutName: "佈局名稱",
        layoutDefaultName: "佈局 %d",
        save: "儲存",
        apply: "套用",
        delete: "刪除",
        layoutsEmpty: "儲存視窗現在的位置，按一下即可恢復。",
        layoutApplied: "%2$d 個視窗中有 %1$d 個已回到原位。",
        missionControlNote: "macOS 不允許其他 App 更改「指揮中心」排列視窗的方式。要保持整齊，請使用「全部排列」，或隨時套用已儲存的佈局。"
    )

    static let zhHK = zhTW
}
