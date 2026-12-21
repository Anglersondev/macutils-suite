// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// Breaks: a gentle reminder to rest the eyes and stretch after a stretch of use, reset when you step away.
struct BreaksStrings {
    let title: String
    let hubDescription: String
    let panelCaption: String
    let panelPaused: String
    let enable: String
    let every: String
    let length: String
    let minutes: String
    let seconds: String
    let style: String
    let styleCard: String
    let styleFullScreen: String
    let reminderTitle: String
    let reminderBody: String
    let start: String
    let snooze: String
    let skip: String
    let done: String
    let pauseHour: String
    let resume: String

    static func localized(_ language: AppLanguage) -> BreaksStrings {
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

    static let enUS = BreaksStrings(
        title: "Breaks",
        hubDescription: "Reminds you to rest your eyes and stretch after a while at the Mac. If you step away, the count starts over by itself.",
        panelCaption: "Next break in %@",
        panelPaused: "Reminders paused",
        enable: "Remind me to take breaks",
        every: "Every",
        length: "Break length",
        minutes: "%d min",
        seconds: "%d s",
        style: "How to remind",
        styleCard: "A quiet card in the corner",
        styleFullScreen: "Full screen, with a countdown",
        reminderTitle: "Time for a break",
        reminderBody: "Look at something far away, stand up and stretch a little.",
        start: "Take a break",
        snooze: "In 5 min",
        skip: "Skip",
        done: "Break done. Nice work!",
        pauseHour: "Pause reminders for 1 hour",
        resume: "Resume reminders"
    )

    static let ptBR = BreaksStrings(
        title: "Pausas",
        hubDescription: "Lembra você de descansar os olhos e alongar depois de um tempo no Mac. Se você sair do computador, a contagem recomeça sozinha.",
        panelCaption: "Próxima pausa em %@",
        panelPaused: "Lembretes pausados",
        enable: "Lembrar de fazer pausas",
        every: "A cada",
        length: "Duração da pausa",
        minutes: "%d min",
        seconds: "%d s",
        style: "Como avisar",
        styleCard: "Aviso discreto no canto",
        styleFullScreen: "Tela inteira, com contagem",
        reminderTitle: "Hora de uma pausa",
        reminderBody: "Olhe para algo longe, levante e alongue um pouco.",
        start: "Fazer pausa",
        snooze: "Daqui a 5 min",
        skip: "Pular",
        done: "Pausa feita. Bom trabalho!",
        pauseHour: "Pausar lembretes por 1 hora",
        resume: "Voltar os lembretes"
    )

    static let tr = BreaksStrings(
        title: "Molalar",
        hubDescription: "Mac başında bir süre kaldıktan sonra gözlerinizi dinlendirmenizi ve esnemenizi hatırlatır. Bilgisayardan uzaklaşırsanız sayım kendiliğinden baştan başlar.",
        panelCaption: "Sonraki mola %@ sonra",
        panelPaused: "Hatırlatmalar duraklatıldı",
        enable: "Mola vermemi hatırlat",
        every: "Her",
        length: "Mola süresi",
        minutes: "%d dk",
        seconds: "%d sn",
        style: "Nasıl hatırlatılsın",
        styleCard: "Köşede sade bir kart",
        styleFullScreen: "Tam ekran, geri sayımlı",
        reminderTitle: "Mola zamanı",
        reminderBody: "Uzaktaki bir şeye bakın, kalkın ve biraz esneyin.",
        start: "Mola ver",
        snooze: "5 dk sonra",
        skip: "Atla",
        done: "Mola bitti. Aferin!",
        pauseHour: "Hatırlatmaları 1 saat duraklat",
        resume: "Hatırlatmaları sürdür"
    )

    static let ru = BreaksStrings(
        title: "Перерывы",
        hubDescription: "Напоминает дать отдых глазам и размяться после работы за Mac. Если вы отойдёте от компьютера, отсчёт сам начнётся заново.",
        panelCaption: "Следующий перерыв через %@",
        panelPaused: "Напоминания приостановлены",
        enable: "Напоминать о перерывах",
        every: "Каждые",
        length: "Длительность перерыва",
        minutes: "%d мин",
        seconds: "%d с",
        style: "Как напоминать",
        styleCard: "Неброская карточка в углу",
        styleFullScreen: "Во весь экран, с обратным отсчётом",
        reminderTitle: "Пора сделать перерыв",
        reminderBody: "Посмотрите вдаль, встаньте и немного потянитесь.",
        start: "Сделать перерыв",
        snooze: "Через 5 мин",
        skip: "Пропустить",
        done: "Перерыв окончен. Отлично!",
        pauseHour: "Приостановить напоминания на 1 час",
        resume: "Возобновить напоминания"
    )

    static let es = BreaksStrings(
        title: "Pausas",
        hubDescription: "Te recuerda descansar la vista y estirarte después de un rato en el Mac. Si te alejas del ordenador, la cuenta vuelve a empezar sola.",
        panelCaption: "Próxima pausa en %@",
        panelPaused: "Recordatorios en pausa",
        enable: "Recordarme hacer pausas",
        every: "Cada",
        length: "Duración de la pausa",
        minutes: "%d min",
        seconds: "%d s",
        style: "Cómo avisar",
        styleCard: "Una tarjeta discreta en la esquina",
        styleFullScreen: "Pantalla completa, con cuenta atrás",
        reminderTitle: "Hora de una pausa",
        reminderBody: "Mira algo lejano, levántate y estírate un poco.",
        start: "Hacer pausa",
        snooze: "En 5 min",
        skip: "Saltar",
        done: "Pausa hecha. ¡Buen trabajo!",
        pauseHour: "Pausar recordatorios 1 hora",
        resume: "Reanudar recordatorios"
    )

    static let sk = BreaksStrings(
        title: "Prestávky",
        hubDescription: "Pripomenie vám oddýchnuť si oči a ponaťahovať sa po chvíli pri Macu. Ak od počítača odídete, odpočet sa sám začne odznova.",
        panelCaption: "Ďalšia prestávka o %@",
        panelPaused: "Pripomienky pozastavené",
        enable: "Pripomínať prestávky",
        every: "Každých",
        length: "Dĺžka prestávky",
        minutes: "%d min",
        seconds: "%d s",
        style: "Ako pripomenúť",
        styleCard: "Nenápadná karta v rohu",
        styleFullScreen: "Celá obrazovka s odpočtom",
        reminderTitle: "Čas na prestávku",
        reminderBody: "Pozrite sa do diaľky, vstaňte a trochu sa ponaťahujte.",
        start: "Dať si prestávku",
        snooze: "O 5 min",
        skip: "Preskočiť",
        done: "Prestávka hotová. Dobrá práca!",
        pauseHour: "Pozastaviť pripomienky na 1 hodinu",
        resume: "Obnoviť pripomienky"
    )

    static let de = BreaksStrings(
        title: "Pausen",
        hubDescription: "Erinnert dich, nach einer Weile am Mac die Augen auszuruhen und dich zu strecken. Gehst du weg, beginnt die Zählung von selbst neu.",
        panelCaption: "Nächste Pause in %@",
        panelPaused: "Erinnerungen pausiert",
        enable: "An Pausen erinnern",
        every: "Alle",
        length: "Pausenlänge",
        minutes: "%d Min.",
        seconds: "%d Sek.",
        style: "Wie erinnern",
        styleCard: "Eine ruhige Karte in der Ecke",
        styleFullScreen: "Vollbild, mit Countdown",
        reminderTitle: "Zeit für eine Pause",
        reminderBody: "Schau in die Ferne, steh auf und streck dich ein wenig.",
        start: "Pause machen",
        snooze: "In 5 Min.",
        skip: "Überspringen",
        done: "Pause geschafft. Gut gemacht!",
        pauseHour: "Erinnerungen 1 Stunde pausieren",
        resume: "Erinnerungen fortsetzen"
    )

    static let fr = BreaksStrings(
        title: "Pauses",
        hubDescription: "Vous rappelle de reposer vos yeux et de vous étirer après un moment sur le Mac. Si vous vous éloignez, le décompte repart de zéro tout seul.",
        panelCaption: "Prochaine pause dans %@",
        panelPaused: "Rappels en pause",
        enable: "Me rappeler de faire des pauses",
        every: "Toutes les",
        length: "Durée de la pause",
        minutes: "%d min",
        seconds: "%d s",
        style: "Comment rappeler",
        styleCard: "Une carte discrète dans le coin",
        styleFullScreen: "Plein écran, avec compte à rebours",
        reminderTitle: "C’est l’heure d’une pause",
        reminderBody: "Regardez au loin, levez-vous et étirez-vous un peu.",
        start: "Faire une pause",
        snooze: "Dans 5 min",
        skip: "Passer",
        done: "Pause terminée. Bravo\u{00A0}!",
        pauseHour: "Suspendre les rappels 1 heure",
        resume: "Reprendre les rappels"
    )

    static let it = BreaksStrings(
        title: "Pause",
        hubDescription: "Ti ricorda di riposare gli occhi e sgranchirti dopo un po’ al Mac. Se ti allontani, il conteggio riparte da solo.",
        panelCaption: "Prossima pausa tra %@",
        panelPaused: "Promemoria in pausa",
        enable: "Ricordami di fare pause",
        every: "Ogni",
        length: "Durata della pausa",
        minutes: "%d min",
        seconds: "%d s",
        style: "Come avvisare",
        styleCard: "Una scheda discreta nell’angolo",
        styleFullScreen: "Schermo intero, con conto alla rovescia",
        reminderTitle: "È ora di una pausa",
        reminderBody: "Guarda lontano, alzati e sgranchisciti un po’.",
        start: "Fai una pausa",
        snooze: "Tra 5 min",
        skip: "Salta",
        done: "Pausa fatta. Ottimo lavoro!",
        pauseHour: "Sospendi promemoria per 1 ora",
        resume: "Riprendi promemoria"
    )

    static let ja = BreaksStrings(
        title: "休憩",
        hubDescription: "Macをしばらく使ったら、目を休めてストレッチするよう知らせます。席を離れると、カウントは自動でやり直しになります。",
        panelCaption: "次の休憩まで %@",
        panelPaused: "リマインダー一時停止中",
        enable: "休憩を知らせる",
        every: "間隔",
        length: "休憩の長さ",
        minutes: "%d分",
        seconds: "%d秒",
        style: "知らせ方",
        styleCard: "隅に控えめなカード",
        styleFullScreen: "全画面、カウントダウン付き",
        reminderTitle: "休憩の時間です",
        reminderBody: "遠くを見て、立ち上がって少しストレッチしましょう。",
        start: "休憩する",
        snooze: "5分後",
        skip: "スキップ",
        done: "休憩完了。お疲れさまでした!",
        pauseHour: "リマインダーを1時間止める",
        resume: "リマインダーを再開"
    )

    static let ko = BreaksStrings(
        title: "휴식",
        hubDescription: "Mac을 한동안 사용하면 눈을 쉬고 스트레칭하라고 알려 줍니다. 자리를 비우면 카운트가 저절로 다시 시작됩니다.",
        panelCaption: "다음 휴식까지 %@",
        panelPaused: "알림 일시 정지됨",
        enable: "휴식 알림 받기",
        every: "간격",
        length: "휴식 시간",
        minutes: "%d분",
        seconds: "%d초",
        style: "알림 방식",
        styleCard: "구석에 조용한 카드",
        styleFullScreen: "전체 화면, 카운트다운 포함",
        reminderTitle: "휴식할 시간입니다",
        reminderBody: "먼 곳을 바라보고, 일어나서 가볍게 스트레칭하세요.",
        start: "휴식하기",
        snooze: "5분 후",
        skip: "건너뛰기",
        done: "휴식 완료. 수고했어요!",
        pauseHour: "1시간 동안 알림 일시 정지",
        resume: "알림 다시 받기"
    )

    static let uk = BreaksStrings(
        title: "Перерви",
        hubDescription: "Нагадує дати відпочинок очам і розім’ятися після роботи за Mac. Якщо ви відійдете від комп’ютера, відлік сам почнеться знову.",
        panelCaption: "Наступна перерва через %@",
        panelPaused: "Нагадування призупинено",
        enable: "Нагадувати про перерви",
        every: "Кожні",
        length: "Тривалість перерви",
        minutes: "%d хв",
        seconds: "%d с",
        style: "Як нагадувати",
        styleCard: "Непомітна картка в куті",
        styleFullScreen: "На весь екран, зі зворотним відліком",
        reminderTitle: "Час для перерви",
        reminderBody: "Подивіться вдалину, встаньте й трохи потягніться.",
        start: "Зробити перерву",
        snooze: "Через 5 хв",
        skip: "Пропустити",
        done: "Перерву завершено. Чудово!",
        pauseHour: "Призупинити нагадування на 1 годину",
        resume: "Відновити нагадування"
    )

    static let zhHans = BreaksStrings(
        title: "休息",
        hubDescription: "在 Mac 前待一段时间后，提醒你让眼睛休息并伸展一下。离开电脑时，计时会自动重新开始。",
        panelCaption: "%@后休息",
        panelPaused: "提醒已暂停",
        enable: "提醒我休息",
        every: "间隔",
        length: "休息时长",
        minutes: "%d 分钟",
        seconds: "%d 秒",
        style: "提醒方式",
        styleCard: "角落里的低调卡片",
        styleFullScreen: "全屏，带倒计时",
        reminderTitle: "该休息一下了",
        reminderBody: "看看远处，站起来伸展一下。",
        start: "休息一下",
        snooze: "5 分钟后",
        skip: "跳过",
        done: "休息完成。干得好！",
        pauseHour: "暂停提醒 1 小时",
        resume: "恢复提醒"
    )

    static let zhTW = BreaksStrings(
        title: "休息",
        hubDescription: "在 Mac 前待一段時間後，提醒你讓眼睛休息並伸展一下。離開電腦時，計時會自動重新開始。",
        panelCaption: "%@後休息",
        panelPaused: "提醒已暫停",
        enable: "提醒我休息",
        every: "間隔",
        length: "休息時間",
        minutes: "%d 分鐘",
        seconds: "%d 秒",
        style: "提醒方式",
        styleCard: "角落裡的低調卡片",
        styleFullScreen: "全螢幕，附倒數計時",
        reminderTitle: "該休息一下了",
        reminderBody: "看看遠方，站起來伸展一下。",
        start: "休息一下",
        snooze: "5 分鐘後",
        skip: "略過",
        done: "休息完成。做得好！",
        pauseHour: "暫停提醒 1 小時",
        resume: "恢復提醒"
    )

    static let zhHK = zhTW
}

extension BreaksStrings {
    static func floatingCountdown(_ language: AppLanguage) -> String {
        switch language {
        case .enUS: return "Show floating countdown"
        case .ptBR: return "Mostrar contador flutuante"
        case .tr: return "Kayan geri sayımı göster"
        case .ru: return "Показывать плавающий таймер"
        case .es: return "Mostrar cuenta atrás flotante"
        case .sk: return "Zobraziť plávajúci odpočet"
        case .de: return "Schwebenden Countdown anzeigen"
        case .fr: return "Afficher le décompte flottant"
        case .it: return "Mostra il conto alla rovescia fluttuante"
        case .ja: return "フローティングカウントダウンを表示"
        case .ko: return "플로팅 카운트다운 표시"
        case .uk: return "Показувати плаваючий таймер"
        case .zhHans: return "显示浮动倒计时"
        case .zhTW, .zhHK: return "顯示浮動倒數"
        case .nl: return "Toon zwevende aftelling"
        case .cs: return "Zobrazit plovoucí odpočet"
        case .ca: return "Mostra el compte enrere flotant"
        }
    }
}
