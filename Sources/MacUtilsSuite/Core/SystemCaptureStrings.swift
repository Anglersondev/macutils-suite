// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// Mac screenshots, supercharged: a panel of actions after every ⌘⇧3, ⌘⇧4 and ⌘⇧5 capture.
struct SystemCaptureStrings {
    let title: String
    let hubDescription: String
    let howTo: String
    let folder: String
    let openFolder: String
    let hideThumbnail: String
    let hideThumbnailCaption: String
    let dismissAfter: String
    let secondsFormat: String
    let never: String
    let copy: String
    let copyText: String
    let edit: String
    let editVideo: String
    let pin: String
    let airDrop: String
    let showInFinder: String
    let delete: String
    let copied: String
    let dragHint: String
    let close: String

    static func localized(_ language: AppLanguage) -> SystemCaptureStrings {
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

    static func temporaryImages(_ language: AppLanguage) -> String {
        switch language {
        case .enUS: return "Keep screenshots only when you save them"
        case .ptBR: return "Guardar prints só quando clicar em Salvar"
        case .tr: return "Ekran görüntülerini yalnızca kaydedince sakla"
        case .ru: return "Хранить снимки экрана только после сохранения"
        case .es: return "Conservar capturas solo cuando se guarden"
        case .sk: return "Ponechať snímky obrazovky len po uložení"
        case .de: return "Screenshots nur beim Speichern behalten"
        case .fr: return "Conserver les captures uniquement après enregistrement"
        case .it: return "Conserva le istantanee solo quando le salvi"
        case .ja: return "保存したスクリーンショットだけを残す"
        case .ko: return "저장한 스크린샷만 보관"
        case .uk: return "Зберігати знімки екрана лише після натискання «Зберегти»"
        case .zhHans: return "仅保留手动保存的截屏"
        case .zhTW, .zhHK: return "僅保留手動儲存的截圖"
        case .nl: return "Bewaar schermafbeeldingen alleen als je ze opslaat"
        case .cs: return "Ponechat snímky obrazovky jen po uložení"
        case .ca: return "Conserva les captures només quan les desis"
        }
    }

    static func preview(_ language: AppLanguage) -> String {
        switch language {
        case .enUS: return "Open full-screen preview"
        case .ptBR: return "Abrir prévia em tela cheia"
        case .tr: return "Tam ekran önizlemeyi aç"
        case .ru: return "Открыть полноэкранный просмотр"
        case .es: return "Abrir vista previa a pantalla completa"
        case .sk: return "Otvoriť náhľad na celej obrazovke"
        case .de: return "Vorschau im Vollbild öffnen"
        case .fr: return "Ouvrir l’aperçu en plein écran"
        case .it: return "Apri anteprima a schermo intero"
        case .ja: return "フルスクリーンでプレビューを開く"
        case .ko: return "전체 화면 미리보기 열기"
        case .uk: return "Відкрити повноекранний перегляд"
        case .zhHans: return "打开全屏预览"
        case .zhTW, .zhHK: return "開啟全螢幕預覽"
        case .nl: return "Open voorvertoning op volledig scherm"
        case .cs: return "Otevřít náhled na celou obrazovku"
        case .ca: return "Obre la previsualització a pantalla completa"
        }
    }

    static let enUS = SystemCaptureStrings(
        title: "Mac screenshots, supercharged",
        hubDescription: "Keep taking screenshots with ⌘⇧3, ⌘⇧4 and ⌘⇧5. After each one, a panel offers copy, text, edit, pin, AirDrop and delete.",
        howTo: "Capture as always with ⌘⇧3, ⌘⇧4 or ⌘⇧5. Open the thumbnail to select text, copy the image, or save a file.",
        folder: "macOS capture folder",
        openFolder: "Show folder",
        hideThumbnail: "Hide the macOS floating thumbnail",
        hideThumbnailCaption: "The thumbnail holds the file back for a few seconds. It comes back when you turn this off or remove the feature.",
        dismissAfter: "Close the panel after",
        secondsFormat: "%d s",
        never: "Never",
        copy: "Copy",
        copyText: "Copy text",
        edit: "Edit",
        editVideo: "Trim, GIF or export",
        pin: "Pin",
        airDrop: "AirDrop",
        showInFinder: "Show in Finder",
        delete: "Move to Trash",
        copied: "Copied",
        dragHint: "Drag the picture anywhere",
        close: "Close"
    )

    static let ptBR = SystemCaptureStrings(
        title: "Prints do Mac turbinados",
        hubDescription: "Continue tirando prints com ⌘⇧3, ⌘⇧4 e ⌘⇧5. Depois de cada um, um painel oferece copiar, texto, editar, fixar, AirDrop e apagar.",
        howTo: "Capture como sempre com ⌘⇧3, ⌘⇧4 ou ⌘⇧5. Abra a miniatura para selecionar texto, copiar a imagem ou salvar um arquivo.",
        folder: "Pasta de capturas do macOS",
        openFolder: "Mostrar pasta",
        hideThumbnail: "Esconder a miniatura flutuante do macOS",
        hideThumbnailCaption: "A miniatura segura o arquivo por alguns segundos. Ela volta quando você desliga isto ou remove o recurso.",
        dismissAfter: "Fechar o painel depois de",
        secondsFormat: "%d s",
        never: "Nunca",
        copy: "Copiar",
        copyText: "Copiar texto",
        edit: "Editar",
        editVideo: "Cortar, GIF ou exportar",
        pin: "Fixar",
        airDrop: "AirDrop",
        showInFinder: "Mostrar no Finder",
        delete: "Mover para o Lixo",
        copied: "Copiado",
        dragHint: "Arraste a imagem para onde quiser",
        close: "Fechar"
    )

    static let tr = SystemCaptureStrings(
        title: "Mac ekran görüntüleri, güçlendirilmiş",
        hubDescription: "⌘⇧3, ⌘⇧4 ve ⌘⇧5 ile ekran görüntüsü almaya devam edin. Her birinin ardından bir panel kopyalama, metin, düzenleme, sabitleme, AirDrop ve silme sunar.",
        howTo: "Her zamanki gibi ⌘⇧3, ⌘⇧4 veya ⌘⇧5 ile yakalayın. Dosya kaydedilir kaydedilmez panel görünür.",
        folder: "Yakalamalar şuraya kaydedilir",
        openFolder: "Klasörü göster",
        hideThumbnail: "macOS’un yüzen küçük resmini gizle",
        hideThumbnailCaption: "Küçük resim dosyayı birkaç saniye bekletir. Bunu kapattığınızda veya özelliği kaldırdığınızda geri gelir.",
        dismissAfter: "Paneli şu süre sonra kapat",
        secondsFormat: "%d sn",
        never: "Asla",
        copy: "Kopyala",
        copyText: "Metni kopyala",
        edit: "Düzenle",
        editVideo: "Kırp, GIF veya dışa aktar",
        pin: "Sabitle",
        airDrop: "AirDrop",
        showInFinder: "Finder’da göster",
        delete: "Çöp Sepeti’ne taşı",
        copied: "Kopyalandı",
        dragHint: "Resmi istediğiniz yere sürükleyin",
        close: "Kapat"
    )

    static let ru = SystemCaptureStrings(
        title: "Снимки экрана Mac, прокачанные",
        hubDescription: "Делайте снимки как раньше: ⌘⇧3, ⌘⇧4 и ⌘⇧5. После каждого появляется панель: копировать, текст, правка, закрепить, AirDrop и удалить.",
        howTo: "Снимайте как обычно: ⌘⇧3, ⌘⇧4 или ⌘⇧5. Панель появится, как только файл будет сохранён.",
        folder: "Снимки сохраняются в",
        openFolder: "Показать папку",
        hideThumbnail: "Скрыть плавающую миниатюру macOS",
        hideThumbnailCaption: "Миниатюра задерживает файл на несколько секунд. Она вернётся, когда вы выключите это или удалите функцию.",
        dismissAfter: "Закрывать панель через",
        secondsFormat: "%d с",
        never: "Никогда",
        copy: "Копировать",
        copyText: "Копировать текст",
        edit: "Изменить",
        editVideo: "Обрезать, GIF или экспорт",
        pin: "Закрепить",
        airDrop: "AirDrop",
        showInFinder: "Показать в Finder",
        delete: "Переместить в Корзину",
        copied: "Скопировано",
        dragHint: "Перетащите изображение куда угодно",
        close: "Закрыть"
    )

    static let es = SystemCaptureStrings(
        title: "Capturas del Mac, potenciadas",
        hubDescription: "Sigue capturando con ⌘⇧3, ⌘⇧4 y ⌘⇧5. Después de cada una, un panel ofrece copiar, texto, editar, fijar, AirDrop y eliminar.",
        howTo: "Captura como siempre con ⌘⇧3, ⌘⇧4 o ⌘⇧5. El panel aparece en cuanto se guarda el archivo.",
        folder: "Las capturas se guardan en",
        openFolder: "Mostrar carpeta",
        hideThumbnail: "Ocultar la miniatura flotante de macOS",
        hideThumbnailCaption: "La miniatura retiene el archivo unos segundos. Vuelve cuando desactivas esto o quitas la función.",
        dismissAfter: "Cerrar el panel tras",
        secondsFormat: "%d s",
        never: "Nunca",
        copy: "Copiar",
        copyText: "Copiar texto",
        edit: "Editar",
        editVideo: "Recortar, GIF o exportar",
        pin: "Fijar",
        airDrop: "AirDrop",
        showInFinder: "Mostrar en Finder",
        delete: "Trasladar a la Papelera",
        copied: "Copiado",
        dragHint: "Arrastra la imagen donde quieras",
        close: "Cerrar"
    )

    static let sk = SystemCaptureStrings(
        title: "Snímky obrazovky Macu, vylepšené",
        hubDescription: "Snímajte ďalej cez ⌘⇧3, ⌘⇧4 a ⌘⇧5. Po každom snímku panel ponúkne kopírovanie, text, úpravy, pripnutie, AirDrop a vymazanie.",
        howTo: "Snímajte ako vždy cez ⌘⇧3, ⌘⇧4 alebo ⌘⇧5. Panel sa zobrazí hneď, ako sa súbor uloží.",
        folder: "Snímky sa ukladajú do",
        openFolder: "Zobraziť priečinok",
        hideThumbnail: "Skryť plávajúcu miniatúru macOS",
        hideThumbnailCaption: "Miniatúra zdrží súbor o pár sekúnd. Vráti sa, keď toto vypnete alebo funkciu odstránite.",
        dismissAfter: "Zavrieť panel po",
        secondsFormat: "%d s",
        never: "Nikdy",
        copy: "Kopírovať",
        copyText: "Kopírovať text",
        edit: "Upraviť",
        editVideo: "Orezať, GIF alebo export",
        pin: "Pripnúť",
        airDrop: "AirDrop",
        showInFinder: "Zobraziť vo Finderi",
        delete: "Presunúť do Koša",
        copied: "Skopírované",
        dragHint: "Presuňte obrázok kamkoľvek",
        close: "Zavrieť"
    )

    static let de = SystemCaptureStrings(
        title: "Mac-Bildschirmfotos, aufgemotzt",
        hubDescription: "Mach weiter Bildschirmfotos mit ⌘⇧3, ⌘⇧4 und ⌘⇧5. Nach jedem bietet ein Fenster Kopieren, Text, Bearbeiten, Anheften, AirDrop und Löschen.",
        howTo: "Nimm wie gewohnt mit ⌘⇧3, ⌘⇧4 oder ⌘⇧5 auf. Das Fenster erscheint, sobald die Datei gesichert ist.",
        folder: "Aufnahmen werden gesichert in",
        openFolder: "Ordner zeigen",
        hideThumbnail: "Schwebende Miniatur von macOS ausblenden",
        hideThumbnailCaption: "Die Miniatur hält die Datei ein paar Sekunden zurück. Sie kommt zurück, wenn du das ausschaltest oder die Funktion entfernst.",
        dismissAfter: "Fenster schließen nach",
        secondsFormat: "%d s",
        never: "Nie",
        copy: "Kopieren",
        copyText: "Text kopieren",
        edit: "Bearbeiten",
        editVideo: "Kürzen, GIF oder exportieren",
        pin: "Anheften",
        airDrop: "AirDrop",
        showInFinder: "Im Finder zeigen",
        delete: "In den Papierkorb legen",
        copied: "Kopiert",
        dragHint: "Zieh das Bild, wohin du willst",
        close: "Schließen"
    )

    static let fr = SystemCaptureStrings(
        title: "Captures du Mac, boostées",
        hubDescription: "Continuez à capturer avec ⌘⇧3, ⌘⇧4 et ⌘⇧5. Après chaque capture, un panneau propose copier, texte, modifier, épingler, AirDrop et supprimer.",
        howTo: "Capturez comme d’habitude avec ⌘⇧3, ⌘⇧4 ou ⌘⇧5. Le panneau apparaît dès que le fichier est enregistré.",
        folder: "Les captures sont enregistrées dans",
        openFolder: "Afficher le dossier",
        hideThumbnail: "Masquer la vignette flottante de macOS",
        hideThumbnailCaption: "La vignette retient le fichier quelques secondes. Elle revient quand vous désactivez ceci ou retirez la fonction.",
        dismissAfter: "Fermer le panneau après",
        secondsFormat: "%d s",
        never: "Jamais",
        copy: "Copier",
        copyText: "Copier le texte",
        edit: "Modifier",
        editVideo: "Couper, GIF ou exporter",
        pin: "Épingler",
        airDrop: "AirDrop",
        showInFinder: "Afficher dans le Finder",
        delete: "Placer dans la corbeille",
        copied: "Copié",
        dragHint: "Faites glisser l’image où vous voulez",
        close: "Fermer"
    )

    static let it = SystemCaptureStrings(
        title: "Screenshot del Mac, potenziati",
        hubDescription: "Continua a catturare con ⌘⇧3, ⌘⇧4 e ⌘⇧5. Dopo ognuno, un pannello offre copia, testo, modifica, fissa, AirDrop ed elimina.",
        howTo: "Cattura come sempre con ⌘⇧3, ⌘⇧4 o ⌘⇧5. Il pannello appare appena il file è salvato.",
        folder: "Le catture vengono salvate in",
        openFolder: "Mostra cartella",
        hideThumbnail: "Nascondi la miniatura mobile di macOS",
        hideThumbnailCaption: "La miniatura trattiene il file per qualche secondo. Torna quando disattivi questa opzione o rimuovi la funzione.",
        dismissAfter: "Chiudi il pannello dopo",
        secondsFormat: "%d s",
        never: "Mai",
        copy: "Copia",
        copyText: "Copia testo",
        edit: "Modifica",
        editVideo: "Taglia, GIF o esporta",
        pin: "Fissa",
        airDrop: "AirDrop",
        showInFinder: "Mostra nel Finder",
        delete: "Sposta nel Cestino",
        copied: "Copiato",
        dragHint: "Trascina l’immagine dove vuoi",
        close: "Chiudi"
    )

    static let ja = SystemCaptureStrings(
        title: "Mac のスクリーンショットをパワーアップ",
        hubDescription: "これまでどおり ⌘⇧3、⌘⇧4、⌘⇧5 で撮影できます。撮影のたびに、コピー、テキスト、編集、ピン留め、AirDrop、削除ができるパネルが出ます。",
        howTo: "いつもどおり ⌘⇧3、⌘⇧4、⌘⇧5 で撮影してください。ファイルが保存されるとすぐにパネルが出ます。",
        folder: "保存先",
        openFolder: "フォルダを表示",
        hideThumbnail: "macOS のフローティングサムネールを隠す",
        hideThumbnailCaption: "サムネールはファイルの保存を数秒遅らせます。これをオフにするか機能を削除すると元に戻ります。",
        dismissAfter: "パネルを閉じるまで",
        secondsFormat: "%d 秒",
        never: "しない",
        copy: "コピー",
        copyText: "テキストをコピー",
        edit: "編集",
        editVideo: "トリミング、GIF、書き出し",
        pin: "ピン留め",
        airDrop: "AirDrop",
        showInFinder: "Finder で表示",
        delete: "ゴミ箱に入れる",
        copied: "コピーしました",
        dragHint: "画像を好きな場所にドラッグ",
        close: "閉じる"
    )

    static let ko = SystemCaptureStrings(
        title: "Mac 스크린샷 강화",
        hubDescription: "⌘⇧3, ⌘⇧4, ⌘⇧5로 계속 캡처하세요. 캡처할 때마다 복사, 텍스트, 편집, 고정, AirDrop, 삭제가 있는 패널이 나타납니다.",
        howTo: "평소처럼 ⌘⇧3, ⌘⇧4 또는 ⌘⇧5로 캡처하세요. 파일이 저장되자마자 패널이 나타납니다.",
        folder: "캡처 저장 위치",
        openFolder: "폴더 보기",
        hideThumbnail: "macOS 플로팅 썸네일 숨기기",
        hideThumbnailCaption: "썸네일은 파일 저장을 몇 초 늦춥니다. 이 옵션을 끄거나 기능을 제거하면 다시 나타납니다.",
        dismissAfter: "패널 닫기",
        secondsFormat: "%d초 후",
        never: "안 함",
        copy: "복사",
        copyText: "텍스트 복사",
        edit: "편집",
        editVideo: "자르기, GIF 또는 내보내기",
        pin: "고정",
        airDrop: "AirDrop",
        showInFinder: "Finder에서 보기",
        delete: "휴지통으로 이동",
        copied: "복사됨",
        dragHint: "이미지를 원하는 곳으로 드래그하세요",
        close: "닫기"
    )

    static let uk = SystemCaptureStrings(
        title: "Знімки екрана Mac, прокачані",
        hubDescription: "Робіть знімки як раніше: ⌘⇧3, ⌘⇧4 і ⌘⇧5. Після кожного з’являється панель: копіювати, текст, редагувати, закріпити, AirDrop і видалити.",
        howTo: "Знімайте як завжди: ⌘⇧3, ⌘⇧4 або ⌘⇧5. Панель з’явиться, щойно файл буде збережено.",
        folder: "Знімки зберігаються в",
        openFolder: "Показати папку",
        hideThumbnail: "Сховати плаваючу мініатюру macOS",
        hideThumbnailCaption: "Мініатюра затримує файл на кілька секунд. Вона повернеться, коли ви вимкнете це або видалите функцію.",
        dismissAfter: "Закривати панель через",
        secondsFormat: "%d с",
        never: "Ніколи",
        copy: "Копіювати",
        copyText: "Копіювати текст",
        edit: "Редагувати",
        editVideo: "Обрізати, GIF або експорт",
        pin: "Закріпити",
        airDrop: "AirDrop",
        showInFinder: "Показати у Finder",
        delete: "Перемістити в Смітник",
        copied: "Скопійовано",
        dragHint: "Перетягніть зображення куди завгодно",
        close: "Закрити"
    )

    static let zhHans = SystemCaptureStrings(
        title: "增强版 Mac 截屏",
        hubDescription: "继续用 ⌘⇧3、⌘⇧4 和 ⌘⇧5 截屏。每次截屏后，面板提供拷贝、文本、编辑、固定、隔空投送和删除。",
        howTo: "像平常一样用 ⌘⇧3、⌘⇧4 或 ⌘⇧5 截屏。文件一保存，面板就会出现。",
        folder: "截屏保存在",
        openFolder: "显示文件夹",
        hideThumbnail: "隐藏 macOS 浮动缩略图",
        hideThumbnailCaption: "缩略图会让文件晚几秒保存。关闭此项或移除功能后它会恢复。",
        dismissAfter: "面板关闭时间",
        secondsFormat: "%d 秒",
        never: "永不",
        copy: "拷贝",
        copyText: "拷贝文本",
        edit: "编辑",
        editVideo: "剪辑、GIF 或导出",
        pin: "固定",
        airDrop: "隔空投送",
        showInFinder: "在访达中显示",
        delete: "移到废纸篓",
        copied: "已拷贝",
        dragHint: "把图片拖到任何地方",
        close: "关闭"
    )

    static let zhTW = SystemCaptureStrings(
        title: "加強版 Mac 截圖",
        hubDescription: "繼續用 ⌘⇧3、⌘⇧4 和 ⌘⇧5 截圖。每次截圖後，面板提供拷貝、文字、編輯、釘選、AirDrop 和刪除。",
        howTo: "像平常一樣用 ⌘⇧3、⌘⇧4 或 ⌘⇧5 截圖。檔案一儲存，面板就會出現。",
        folder: "截圖儲存在",
        openFolder: "顯示檔案夾",
        hideThumbnail: "隱藏 macOS 浮動縮覽圖",
        hideThumbnailCaption: "縮覽圖會讓檔案晚幾秒儲存。關閉此項或移除功能後它會恢復。",
        dismissAfter: "面板關閉時間",
        secondsFormat: "%d 秒",
        never: "永不",
        copy: "拷貝",
        copyText: "拷貝文字",
        edit: "編輯",
        editVideo: "剪輯、GIF 或輸出",
        pin: "釘選",
        airDrop: "AirDrop",
        showInFinder: "在 Finder 中顯示",
        delete: "丟到垃圾桶",
        copied: "已拷貝",
        dragHint: "把圖片拖到任何地方",
        close: "關閉"
    )

    static let zhHK = zhTW
}
