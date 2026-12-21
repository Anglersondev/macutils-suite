// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// The floating window: a live piece of another window kept on top of everything.
struct FloatingWindowStrings {
    let title: String
    let hubDescription: String
    let panelCaption: String
    let start: String
    let selectHint: String
    let close: String
    let closeAll: String
    let frameRate: String
    let frameRateLow: String
    let frameRateMedium: String
    let frameRateHigh: String
    let frameRateCaption: String
    let failed: String
    let limit: String

    static func localized(_ language: AppLanguage) -> FloatingWindowStrings {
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

    static let enUS = FloatingWindowStrings(
        title: "Floating Window",
        hubDescription: "Pick a piece of any window, like a video or a spreadsheet, and it stays visible in a small window on top of the others.",
        panelCaption: "Keep a piece of the screen on top",
        start: "Choose an area",
        selectHint: "Drag over the part of the window you want to keep in view. Esc cancels.",
        close: "Close",
        closeAll: "Close all floating windows",
        frameRate: "Smoothness",
        frameRateLow: "Saver (10 frames/s)",
        frameRateMedium: "Normal (20 frames/s)",
        frameRateHigh: "Video (30 frames/s)",
        frameRateCaption: "Fewer frames use less battery. Use Video only for movies and games.",
        failed: "This area can’t be shown. Check the Screen Recording permission.",
        limit: "Up to 3 floating windows at a time."
    )

    static let ptBR = FloatingWindowStrings(
        title: "Janela flutuante",
        hubDescription: "Escolha um pedaço de qualquer janela, como um vídeo ou uma planilha, e ele fica sempre à vista numa janelinha por cima das outras.",
        panelCaption: "Fixe um pedaço da tela por cima",
        start: "Escolher área",
        selectHint: "Arraste sobre a parte da janela que você quer manter à vista. Esc cancela.",
        close: "Fechar",
        closeAll: "Fechar todas as janelas flutuantes",
        frameRate: "Fluidez",
        frameRateLow: "Econômica (10 quadros/s)",
        frameRateMedium: "Normal (20 quadros/s)",
        frameRateHigh: "Vídeo (30 quadros/s)",
        frameRateCaption: "Menos quadros gastam menos bateria. Use Vídeo só para filmes e jogos.",
        failed: "Não deu para mostrar essa área. Confira a permissão de Gravação de Tela.",
        limit: "Até 3 janelas flutuantes ao mesmo tempo."
    )

    static let tr = FloatingWindowStrings(
        title: "Yüzen Pencere",
        hubDescription: "Herhangi bir pencerenin bir parçasını, örneğin bir videoyu veya tabloyu seçin; diğerlerinin üstünde küçük bir pencerede hep görünür kalır.",
        panelCaption: "Ekranın bir parçasını üstte tutun",
        start: "Alan seç",
        selectHint: "Görünür tutmak istediğiniz pencere bölümünün üzerine sürükleyin. Esc iptal eder.",
        close: "Kapat",
        closeAll: "Tüm yüzen pencereleri kapat",
        frameRate: "Akıcılık",
        frameRateLow: "Tasarruf (10 kare/sn)",
        frameRateMedium: "Normal (20 kare/sn)",
        frameRateHigh: "Video (30 kare/sn)",
        frameRateCaption: "Daha az kare daha az pil harcar. Video’yu yalnızca film ve oyunlar için kullanın.",
        failed: "Bu alan gösterilemiyor. Ekran Kaydı iznini kontrol edin.",
        limit: "Aynı anda en fazla 3 yüzen pencere."
    )

    static let ru = FloatingWindowStrings(
        title: "Плавающее окно",
        hubDescription: "Выберите часть любого окна, например видео или таблицу, и она всегда будет видна в маленьком окне поверх остальных.",
        panelCaption: "Часть экрана поверх всех окон",
        start: "Выбрать область",
        selectHint: "Выделите часть окна, которую хотите держать на виду. Esc — отмена.",
        close: "Закрыть",
        closeAll: "Закрыть все плавающие окна",
        frameRate: "Плавность",
        frameRateLow: "Экономно (10 кадров/с)",
        frameRateMedium: "Обычно (20 кадров/с)",
        frameRateHigh: "Видео (30 кадров/с)",
        frameRateCaption: "Меньше кадров — меньше расход батареи. Режим «Видео» нужен только для фильмов и игр.",
        failed: "Не удалось показать эту область. Проверьте разрешение на запись экрана.",
        limit: "Не больше 3 плавающих окон одновременно."
    )

    static let es = FloatingWindowStrings(
        title: "Ventana flotante",
        hubDescription: "Elige un trozo de cualquier ventana, como un video o una hoja de cálculo, y quedará siempre a la vista en una ventanita encima de las demás.",
        panelCaption: "Mantén un trozo de la pantalla encima",
        start: "Elegir área",
        selectHint: "Arrastra sobre la parte de la ventana que quieres tener a la vista. Esc cancela.",
        close: "Cerrar",
        closeAll: "Cerrar todas las ventanas flotantes",
        frameRate: "Fluidez",
        frameRateLow: "Ahorro (10 cuadros/s)",
        frameRateMedium: "Normal (20 cuadros/s)",
        frameRateHigh: "Video (30 cuadros/s)",
        frameRateCaption: "Menos cuadros gastan menos batería. Usa Video solo para películas y juegos.",
        failed: "No se pudo mostrar esta área. Revisa el permiso de Grabación de pantalla.",
        limit: "Hasta 3 ventanas flotantes a la vez."
    )

    static let sk = FloatingWindowStrings(
        title: "Plávajúce okno",
        hubDescription: "Vyberte časť ľubovoľného okna, napríklad video alebo tabuľku, a zostane stále viditeľná v malom okne nad ostatnými.",
        panelCaption: "Časť obrazovky vždy navrchu",
        start: "Vybrať oblasť",
        selectHint: "Potiahnite cez časť okna, ktorú chcete mať na očiach. Esc zruší.",
        close: "Zavrieť",
        closeAll: "Zavrieť všetky plávajúce okná",
        frameRate: "Plynulosť",
        frameRateLow: "Úsporná (10 snímok/s)",
        frameRateMedium: "Normálna (20 snímok/s)",
        frameRateHigh: "Video (30 snímok/s)",
        frameRateCaption: "Menej snímok šetrí batériu. Video používajte len na filmy a hry.",
        failed: "Túto oblasť nemožno zobraziť. Skontrolujte povolenie Záznam obrazovky.",
        limit: "Najviac 3 plávajúce okná naraz."
    )

    static let de = FloatingWindowStrings(
        title: "Schwebendes Fenster",
        hubDescription: "Wähle einen Teil eines beliebigen Fensters, etwa ein Video oder eine Tabelle, und er bleibt in einem kleinen Fenster über allen anderen sichtbar.",
        panelCaption: "Einen Bildschirmteil oben halten",
        start: "Bereich wählen",
        selectHint: "Ziehe über den Teil des Fensters, den du im Blick behalten willst. Esc bricht ab.",
        close: "Schließen",
        closeAll: "Alle schwebenden Fenster schließen",
        frameRate: "Flüssigkeit",
        frameRateLow: "Sparsam (10 Bilder/s)",
        frameRateMedium: "Normal (20 Bilder/s)",
        frameRateHigh: "Video (30 Bilder/s)",
        frameRateCaption: "Weniger Bilder sparen Akku. Nutze Video nur für Filme und Spiele.",
        failed: "Dieser Bereich kann nicht angezeigt werden. Prüfe die Berechtigung für Bildschirmaufnahme.",
        limit: "Bis zu 3 schwebende Fenster gleichzeitig."
    )

    static let fr = FloatingWindowStrings(
        title: "Fenêtre flottante",
        hubDescription: "Choisissez une partie de n’importe quelle fenêtre, comme une vidéo ou un tableur, et elle reste visible dans une petite fenêtre au-dessus des autres.",
        panelCaption: "Gardez une partie de l’écran au premier plan",
        start: "Choisir une zone",
        selectHint: "Faites glisser sur la partie de la fenêtre à garder en vue. Échap annule.",
        close: "Fermer",
        closeAll: "Fermer toutes les fenêtres flottantes",
        frameRate: "Fluidité",
        frameRateLow: "Économie (10 images/s)",
        frameRateMedium: "Normale (20 images/s)",
        frameRateHigh: "Vidéo (30 images/s)",
        frameRateCaption: "Moins d’images consomment moins de batterie. Utilisez Vidéo seulement pour les films et les jeux.",
        failed: "Impossible d’afficher cette zone. Vérifiez l’autorisation Enregistrement de l’écran.",
        limit: "Jusqu’à 3 fenêtres flottantes à la fois."
    )

    static let it = FloatingWindowStrings(
        title: "Finestra fluttuante",
        hubDescription: "Scegli una parte di qualsiasi finestra, come un video o un foglio di calcolo, e resta sempre visibile in una finestrella sopra le altre.",
        panelCaption: "Tieni una parte dello schermo in primo piano",
        start: "Scegli area",
        selectHint: "Trascina sulla parte della finestra che vuoi tenere sott’occhio. Esc annulla.",
        close: "Chiudi",
        closeAll: "Chiudi tutte le finestre fluttuanti",
        frameRate: "Fluidità",
        frameRateLow: "Risparmio (10 fotogrammi/s)",
        frameRateMedium: "Normale (20 fotogrammi/s)",
        frameRateHigh: "Video (30 fotogrammi/s)",
        frameRateCaption: "Meno fotogrammi consumano meno batteria. Usa Video solo per film e giochi.",
        failed: "Impossibile mostrare quest’area. Controlla il permesso Registrazione schermo.",
        limit: "Fino a 3 finestre fluttuanti alla volta."
    )

    static let ja = FloatingWindowStrings(
        title: "フローティングウインドウ",
        hubDescription: "ビデオや表など、任意のウインドウの一部を選ぶと、小さなウインドウとして常にほかのウインドウの前に表示されます。",
        panelCaption: "画面の一部を最前面に表示",
        start: "範囲を選択",
        selectHint: "表示し続けたいウインドウの部分をドラッグしてください。Escでキャンセルします。",
        close: "閉じる",
        closeAll: "すべてのフローティングウインドウを閉じる",
        frameRate: "なめらかさ",
        frameRateLow: "省電力 (10フレーム/秒)",
        frameRateMedium: "標準 (20フレーム/秒)",
        frameRateHigh: "ビデオ (30フレーム/秒)",
        frameRateCaption: "フレーム数が少ないほどバッテリーを節約できます。ビデオは映画やゲームだけに使ってください。",
        failed: "この範囲を表示できません。画面収録の許可を確認してください。",
        limit: "フローティングウインドウは同時に3つまでです。"
    )

    static let ko = FloatingWindowStrings(
        title: "플로팅 윈도우",
        hubDescription: "비디오나 스프레드시트처럼 아무 윈도우의 일부를 고르면 작은 윈도우로 항상 다른 윈도우 위에 보입니다.",
        panelCaption: "화면 일부를 맨 위에 고정",
        start: "영역 선택",
        selectHint: "계속 보고 싶은 윈도우 부분 위로 드래그하세요. Esc로 취소합니다.",
        close: "닫기",
        closeAll: "모든 플로팅 윈도우 닫기",
        frameRate: "부드러움",
        frameRateLow: "절약 (초당 10프레임)",
        frameRateMedium: "보통 (초당 20프레임)",
        frameRateHigh: "비디오 (초당 30프레임)",
        frameRateCaption: "프레임이 적을수록 배터리를 덜 씁니다. 비디오는 영화와 게임에만 사용하세요.",
        failed: "이 영역을 표시할 수 없습니다. 화면 기록 권한을 확인하세요.",
        limit: "플로팅 윈도우는 한 번에 3개까지입니다."
    )

    static let uk = FloatingWindowStrings(
        title: "Плаваюче вікно",
        hubDescription: "Виберіть частину будь-якого вікна, наприклад відео чи таблицю, і вона завжди буде видна в маленькому вікні поверх інших.",
        panelCaption: "Частина екрана поверх усіх вікон",
        start: "Вибрати область",
        selectHint: "Виділіть частину вікна, яку хочете тримати на виду. Esc — скасувати.",
        close: "Закрити",
        closeAll: "Закрити всі плаваючі вікна",
        frameRate: "Плавність",
        frameRateLow: "Ощадно (10 кадрів/с)",
        frameRateMedium: "Звичайно (20 кадрів/с)",
        frameRateHigh: "Відео (30 кадрів/с)",
        frameRateCaption: "Менше кадрів — менша витрата батареї. Режим «Відео» потрібен лише для фільмів та ігор.",
        failed: "Не вдалося показати цю область. Перевірте дозвіл на запис екрана.",
        limit: "Не більше 3 плаваючих вікон одночасно."
    )

    static let zhHans = FloatingWindowStrings(
        title: "浮动窗口",
        hubDescription: "选取任意窗口的一部分，例如视频或表格，它会以小窗口的形式始终显示在其他窗口之上。",
        panelCaption: "让屏幕的一部分保持在最前",
        start: "选择区域",
        selectHint: "拖过你想一直看到的窗口部分。按 Esc 取消。",
        close: "关闭",
        closeAll: "关闭所有浮动窗口",
        frameRate: "流畅度",
        frameRateLow: "省电（每秒 10 帧）",
        frameRateMedium: "标准（每秒 20 帧）",
        frameRateHigh: "视频（每秒 30 帧）",
        frameRateCaption: "帧数越少越省电。仅在观看影片和玩游戏时使用“视频”。",
        failed: "无法显示此区域。请检查“录屏”权限。",
        limit: "最多同时显示 3 个浮动窗口。"
    )

    static let zhTW = FloatingWindowStrings(
        title: "浮動視窗",
        hubDescription: "選取任何視窗的一部分，例如影片或試算表，它會以小視窗的形式一直顯示在其他視窗上方。",
        panelCaption: "讓螢幕的一部分保持在最上層",
        start: "選擇區域",
        selectHint: "拖過你想一直看到的視窗部分。按 Esc 取消。",
        close: "關閉",
        closeAll: "關閉所有浮動視窗",
        frameRate: "流暢度",
        frameRateLow: "省電（每秒 10 格）",
        frameRateMedium: "標準（每秒 20 格）",
        frameRateHigh: "影片（每秒 30 格）",
        frameRateCaption: "格數越少越省電。僅在觀看影片和玩遊戲時使用「影片」。",
        failed: "無法顯示此區域。請檢查「螢幕錄製」權限。",
        limit: "最多同時顯示 3 個浮動視窗。"
    )

    static let zhHK = zhTW
}
