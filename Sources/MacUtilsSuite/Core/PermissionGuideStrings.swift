// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint
// Modifications Copyright (C) 2026 Anglerson

import Foundation

/// Strings for the floating permission guide: the little card that walks the
/// person through System Settings and notices the grant by itself. Same
/// contract as the other FeatureStrings structs: memberwise init in
/// declaration order, one static per language, all in this file.
struct PermissionGuideStrings {
    let title: String
    let stepOpen: String
    let stepToggle: String
    let stepReturn: String
    /// Recent macOS asks for one or more confirmations before the switch
    /// sticks; saying so up front keeps people from stopping at the first.
    let stepConfirm: String
    let openSettings: String
    let dragHint: String
    let waiting: String
    let granted: String
    let closeHelp: String
    /// Shown once the wait has gone on a while: the usual cause is an entry
    /// left by an earlier copy of the app, which macOS shows as on but no
    /// longer honours.
    let staleHint: String
    let startOver: String
    let relaunch: String
}

extension FeatureStrings {
    static func permissionGuide(_ language: AppLanguage) -> PermissionGuideStrings {
        switch language {
        case .enUS: return .enUS
        case .ptBR: return .ptBR
        case .tr: return .tr
        case .ru: return .ru
        case .es: return .es
        case .sk: return .sk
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

extension PermissionGuideStrings {
    static let ko = PermissionGuideStrings(
        title: "한 단계만 남았습니다",
        stepOpen: "macOS가 시스템 설정의 올바른 목록을 열었습니다.",
        stepToggle: "그 목록에서 MacUtils Suite를 켜세요.",
        stepReturn: "여기로 돌아오세요. 이 카드가 자동으로 확인합니다.",
        waiting: "권한을 기다리는 중…",
        granted: "권한이 허용되었습니다!",
        closeHelp: "닫기",
        staleHint: "목록에서 이미 켜져 있나요? 그 항목은 이전 앱 사본의 것입니다. 다시 시작하여 교체하세요.",
        startOver: "다시 시작",
        relaunch: "적용하려면 다시 실행",
        stepConfirm: "macOS가 확인을 요청하면 암호나 Touch ID로 인증한 뒤 허용을 클릭하세요. 여러 번 요청할 수 있습니다.",
        openSettings: "시스템 설정 열기",
        dragHint: "목록에 없나요? 이 아이콘을 목록으로 드래그하세요."
    )
    static let uk = PermissionGuideStrings(
        title: "Залишився один крок",
        stepOpen: "macOS відкрила Системні параметри на потрібному списку.",
        stepToggle: "Увімкніть MacUtils Suite у тому списку.",
        stepReturn: "Поверніться. Ця картка помітить сама.",
        waiting: "Очікування дозволу…",
        granted: "Дозвіл надано!",
        closeHelp: "Закрити",
        staleHint: "Вже є в тому списку? Той запис належить попередній копії програми. Почніть заново, щоб замінити її.",
        startOver: "Почати заново",
        relaunch: "Перезапустити для застосування",
        stepConfirm: "Якщо macOS попросить підтвердження, введіть пароль або скористайтеся Touch ID і натисніть «Дозволити». Запит може з’явитися кілька разів.",
        openSettings: "Відкрити Системні параметри",
        dragHint: "Немає в списку? Перетягніть цей значок у список."
    )
}

extension PermissionGuideStrings {
    static let enUS = PermissionGuideStrings(
        title: "One step left",
        stepOpen: "macOS opened System Settings on the right list.",
        stepToggle: "Turn MacUtils Suite on in that list.",
        stepReturn: "Come back. This card notices by itself.",
        waiting: "Waiting for the permission…",
        granted: "Permission granted!",
        closeHelp: "Close",
        staleHint: "Already on in that list? That entry belongs to an earlier copy of the app. Start over to replace it.",
        startOver: "Start over",
        relaunch: "Relaunch to apply",
        stepConfirm: "If macOS asks you to confirm, use your password or Touch ID and click Allow. It may ask more than once.",
        openSettings: "Open System Settings",
        dragHint: "Not in the list? Drag this icon into it."
    )

    static let ptBR = PermissionGuideStrings(
        title: "Falta um passo",
        stepOpen: "O macOS abriu os Ajustes do Sistema na lista certa.",
        stepToggle: "Ligue o MacUtils Suite nessa lista.",
        stepReturn: "Volte para cá. Este cartão percebe sozinho.",
        waiting: "Esperando a permissão…",
        granted: "Permissão concedida!",
        closeHelp: "Fechar",
        staleHint: "Já está ativado nessa lista? Essa entrada pertence a uma cópia anterior do app. Recomece para substituí-la.",
        startOver: "Recomeçar",
        relaunch: "Reabrir para aplicar",
        stepConfirm: "Se o macOS pedir confirmação, use sua senha ou o Touch ID e clique em Permitir. Pode pedir mais de uma vez.",
        openSettings: "Abrir Ajustes do Sistema",
        dragHint: "Não está na lista? Arraste este ícone para ela."
    )

    static let tr = PermissionGuideStrings(
        title: "Bir adım kaldı",
        stepOpen: "macOS, Sistem Ayarları’nı doğru listede açtı.",
        stepToggle: "O listede MacUtils Suite’i açın.",
        stepReturn: "Buraya dönün. Bu kart kendiliğinden fark eder.",
        waiting: "İzin bekleniyor…",
        granted: "İzin verildi!",
        closeHelp: "Kapat",
        staleHint: "Bu listede zaten açık mı? O kayıt uygulamanın önceki bir kopyasına ait. Değiştirmek için baştan başlayın.",
        startOver: "Baştan başla",
        relaunch: "Uygulamak için yeniden başlat",
        stepConfirm: "macOS onay isterse parolanızı veya Touch ID’yi kullanıp İzin Ver’e tıklayın. Birden fazla kez sorabilir.",
        openSettings: "Sistem Ayarları’nı Aç",
        dragHint: "Listede yok mu? Bu simgeyi listeye sürükleyin."
    )

    static let ru = PermissionGuideStrings(
        title: "Остался один шаг",
        stepOpen: "macOS открыл Системные настройки на нужном списке.",
        stepToggle: "Включите MacUtils Suite в этом списке.",
        stepReturn: "Вернитесь сюда. Карточка заметит сама.",
        waiting: "Ожидание разрешения…",
        granted: "Разрешение получено!",
        closeHelp: "Закрыть",
        staleHint: "Уже включено в этом списке? Эта запись относится к прежней копии приложения. Начните заново, чтобы заменить её.",
        startOver: "Начать заново",
        relaunch: "Перезапустить для применения",
        stepConfirm: "Если macOS попросит подтверждение, введите пароль или используйте Touch ID и нажмите «Разрешить». Запрос может появиться несколько раз.",
        openSettings: "Открыть Системные настройки",
        dragHint: "Нет в списке? Перетащите этот значок в список."
    )

    static let es = PermissionGuideStrings(
        title: "Falta un paso",
        stepOpen: "macOS abrió los Ajustes del Sistema en la lista correcta.",
        stepToggle: "Activa MacUtils Suite en esa lista.",
        stepReturn: "Vuelve aquí. Esta tarjeta lo nota sola.",
        waiting: "Esperando el permiso…",
        granted: "¡Permiso concedido!",
        closeHelp: "Cerrar",
        staleHint: "¿Ya está activado en esa lista? Esa entrada pertenece a una copia anterior de la app. Empieza de nuevo para reemplazarla.",
        startOver: "Empezar de nuevo",
        relaunch: "Reabrir para aplicar",
        stepConfirm: "Si macOS pide confirmación, usa tu contraseña o Touch ID y haz clic en Permitir. Puede pedirlo más de una vez.",
        openSettings: "Abrir Ajustes del Sistema",
        dragHint: "¿No aparece en la lista? Arrastra este icono a ella."
    )

    static let sk = PermissionGuideStrings(
        title: "Ostáva jeden krok",
        stepOpen: "macOS otvoril Systémové nastavenia na správnom zozname.",
        stepToggle: "V tomto zozname zapnite MacUtils Suite.",
        stepReturn: "Vráťte sa sem. Táto karta si to všimne sama.",
        waiting: "Čaká sa na povolenie…",
        granted: "Povolenie udelené!",
        closeHelp: "Zavrieť",
        staleHint: "Je to v zozname už zapnuté? Táto položka patrí staršej kópii aplikácie. Začnite znova, aby ste ju nahradili.",
        startOver: "Začať znova",
        relaunch: "Reštartovať na použitie",
        stepConfirm: "Ak macOS požiada o potvrdenie, zadajte heslo alebo použite Touch ID a kliknite na Povoliť. Môže sa to opakovať.",
        openSettings: "Otvoriť Systémové nastavenia",
        dragHint: "Nie je v zozname? Pretiahnite doň túto ikonu."
    )

    static let de = PermissionGuideStrings(
        title: "Ein Schritt fehlt",
        stepOpen: "macOS hat die Systemeinstellungen mit der richtigen Liste geöffnet.",
        stepToggle: "Schalte MacUtils Suite in dieser Liste ein.",
        stepReturn: "Komm zurück. Diese Karte merkt es von selbst.",
        waiting: "Warten auf die Berechtigung…",
        granted: "Berechtigung erteilt!",
        closeHelp: "Schließen",
        staleHint: "In der Liste schon eingeschaltet? Dieser Eintrag gehört zu einer früheren Kopie der App. Neu beginnen, um ihn zu ersetzen.",
        startOver: "Neu beginnen",
        relaunch: "Zum Übernehmen neu starten",
        stepConfirm: "Wenn macOS eine Bestätigung verlangt, gib dein Passwort ein oder nutze Touch ID und klicke auf „Erlauben“. Das kann mehrmals passieren.",
        openSettings: "Systemeinstellungen öffnen",
        dragHint: "Nicht in der Liste? Zieh dieses Symbol hinein."
    )

    static let fr = PermissionGuideStrings(
        title: "Plus qu’une étape",
        stepOpen: "macOS a ouvert les Réglages Système sur la bonne liste.",
        stepToggle: "Activez MacUtils Suite dans cette liste.",
        stepReturn: "Revenez ici. Cette carte le remarque toute seule.",
        waiting: "En attente de l’autorisation…",
        granted: "Autorisation accordée\u{00A0}!",
        closeHelp: "Fermer",
        staleHint: "Déjà activé dans cette liste\u{00A0}? Cette entrée appartient à une copie précédente de l’app. Recommencez pour la remplacer.",
        startOver: "Recommencer",
        relaunch: "Relancer pour appliquer",
        stepConfirm: "Si macOS demande une confirmation, saisissez votre mot de passe ou utilisez Touch ID, puis cliquez sur Autoriser. La demande peut revenir plusieurs fois.",
        openSettings: "Ouvrir Réglages Système",
        dragHint: "Absent de la liste\u{00A0}? Faites-y glisser cette icône."
    )

    static let it = PermissionGuideStrings(
        title: "Manca un passo",
        stepOpen: "macOS ha aperto le Impostazioni di Sistema sull’elenco giusto.",
        stepToggle: "Attiva MacUtils Suite in quell’elenco.",
        stepReturn: "Torna qui. Questa scheda se ne accorge da sola.",
        waiting: "In attesa del permesso…",
        granted: "Permesso concesso!",
        closeHelp: "Chiudi",
        staleHint: "Già attivo in quell’elenco? Quella voce appartiene a una copia precedente dell’app. Ricomincia per sostituirla.",
        startOver: "Ricomincia",
        relaunch: "Riavvia per applicare",
        stepConfirm: "Se macOS chiede conferma, usa la password o Touch ID e fai clic su Consenti. Potrebbe chiederlo più volte.",
        openSettings: "Apri Impostazioni di Sistema",
        dragHint: "Non è nell’elenco? Trascina questa icona nell’elenco."
    )

    static let ja = PermissionGuideStrings(
        title: "あと一歩",
        stepOpen: "macOSがシステム設定の該当リストを開きました。",
        stepToggle: "そのリストでMacUtils Suiteをオンにしてください。",
        stepReturn: "ここに戻ってください。このカードが自動で気づきます。",
        waiting: "許可を待っています…",
        granted: "許可されました！",
        closeHelp: "閉じる",
        staleHint: "リストではすでにオンになっていますか？その項目は以前のコピーのものです。やり直して置き換えてください。",
        startOver: "やり直す",
        relaunch: "再起動して適用",
        stepConfirm: "macOSが確認を求めたら、パスワードまたはTouch IDで認証して「許可」をクリックします。何度か求められることがあります。",
        openSettings: "システム設定を開く",
        dragHint: "リストにない場合は、このアイコンをリストにドラッグしてください。"
    )

    static let zhHans = PermissionGuideStrings(
        title: "还差一步",
        stepOpen: "macOS 已打开系统设置的对应列表。",
        stepToggle: "在列表中开启 MacUtils Suite。",
        stepReturn: "回到这里，本卡片会自动察觉。",
        waiting: "正在等待权限…",
        granted: "权限已授予！",
        closeHelp: "关闭",
        staleHint: "列表里已经打开了？那条记录属于此 App 的早期副本。重新开始以替换它。",
        startOver: "重新开始",
        relaunch: "重新启动以生效",
        stepConfirm: "如果 macOS 要求确认，请输入密码或使用触控 ID，然后点按“允许”。可能会询问不止一次。",
        openSettings: "打开系统设置",
        dragHint: "列表中没有？将此图标拖到列表中。"
    )

    static let zhTW = PermissionGuideStrings(
        title: "只差一步",
        stepOpen: "macOS 已開啟系統設定的對應清單。",
        stepToggle: "在清單中開啟 MacUtils Suite。",
        stepReturn: "回到這裡，本卡片會自動察覺。",
        waiting: "正在等待權限…",
        granted: "已授予權限！",
        closeHelp: "關閉",
        staleHint: "清單裡已經開啟了？那筆項目屬於此 App 的早期副本。重新開始以取代它。",
        startOver: "重新開始",
        relaunch: "重新啟動以套用",
        stepConfirm: "如果 macOS 要求確認，請輸入密碼或使用 Touch ID，然後按一下「允許」。可能會詢問不只一次。",
        openSettings: "打開系統設定",
        dragHint: "列表中沒有？將此圖像拖到列表中。"
    )

    static let zhHK = PermissionGuideStrings(
        title: "只差一步",
        stepOpen: "macOS 已開啟系統設定的對應清單。",
        stepToggle: "在清單中開啟 MacUtils Suite。",
        stepReturn: "回到這裡，本卡片會自動察覺。",
        waiting: "正在等待權限…",
        granted: "已授予權限！",
        closeHelp: "關閉",
        staleHint: "清單裡已經開啟了？那筆項目屬於此 App 的早期副本。重新開始以取代它。",
        startOver: "重新開始",
        relaunch: "重新啟動以套用",
        stepConfirm: "如 macOS 要求確認，請輸入密碼或使用 Touch ID，然後按一下「允許」。可能會詢問多於一次。",
        openSettings: "打開系統設定",
        dragHint: "列表中沒有？將此圖示拖到列表中。"
    )
}
