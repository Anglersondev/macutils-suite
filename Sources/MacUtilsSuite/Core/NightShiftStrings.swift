// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// Night Shift: on or off now and how warm, from Settings and the panel.
struct NightShiftStrings {
    let title: String
    let hubDescription: String
    let toggle: String
    let toggleCaption: String
    let strength: String
    let lessWarm: String
    let moreWarm: String
    let schedule: String
    let unsupported: String

    static func localized(_ language: AppLanguage) -> NightShiftStrings {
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

    static let enUS = NightShiftStrings(
        title: "Night Shift",
        hubDescription: "Turn Night Shift on or off and set its warmth in one click",
        toggle: "Night Shift now",
        toggleCaption: "Stays on until tomorrow morning, or until your schedule turns it off.",
        strength: "Warmth",
        lessWarm: "Less warm",
        moreWarm: "More warm",
        schedule: "Schedule in System Settings",
        unsupported: "This Mac does not support Night Shift."
    )

    static let ptBR = NightShiftStrings(
        title: "Night Shift",
        hubDescription: "Liga e desliga o Night Shift e ajusta o tom num clique",
        toggle: "Night Shift agora",
        toggleCaption: "Fica ligado até amanhã de manhã, ou até o seu agendamento desligar.",
        strength: "Tom",
        lessWarm: "Menos quente",
        moreWarm: "Mais quente",
        schedule: "Agendar nos Ajustes do Sistema",
        unsupported: "Este Mac não tem Night Shift."
    )

    static let tr = NightShiftStrings(
        title: "Night Shift",
        hubDescription: "Night Shift’i tek tıkla açıp kapatın ve sıcaklığını ayarlayın",
        toggle: "Şimdi Night Shift",
        toggleCaption: "Yarın sabaha kadar ya da zamanlamanız kapatana kadar açık kalır.",
        strength: "Sıcaklık",
        lessWarm: "Daha az sıcak",
        moreWarm: "Daha sıcak",
        schedule: "Sistem Ayarları’nda zamanla",
        unsupported: "Bu Mac Night Shift’i desteklemiyor."
    )

    static let ru = NightShiftStrings(
        title: "Night Shift",
        hubDescription: "Включайте Night Shift и меняйте теплоту в один клик",
        toggle: "Night Shift сейчас",
        toggleCaption: "Работает до утра или пока его не выключит расписание.",
        strength: "Теплота",
        lessWarm: "Менее тёплый",
        moreWarm: "Более тёплый",
        schedule: "Расписание в Системных настройках",
        unsupported: "Этот Mac не поддерживает Night Shift."
    )

    static let es = NightShiftStrings(
        title: "Night Shift",
        hubDescription: "Activa o desactiva Night Shift y ajusta su calidez en un clic",
        toggle: "Night Shift ahora",
        toggleCaption: "Sigue activo hasta mañana por la mañana o hasta que lo apague tu horario.",
        strength: "Calidez",
        lessWarm: "Menos cálido",
        moreWarm: "Más cálido",
        schedule: "Programar en Ajustes del Sistema",
        unsupported: "Este Mac no admite Night Shift."
    )

    static let sk = NightShiftStrings(
        title: "Night Shift",
        hubDescription: "Zapnite alebo vypnite Night Shift a nastavte teplotu jedným klikom",
        toggle: "Night Shift teraz",
        toggleCaption: "Zostane zapnutý do rána alebo kým ho nevypne plán.",
        strength: "Teplota",
        lessWarm: "Menej teplé",
        moreWarm: "Teplejšie",
        schedule: "Plán v Systémových nastaveniach",
        unsupported: "Tento Mac nepodporuje Night Shift."
    )

    static let de = NightShiftStrings(
        title: "Night Shift",
        hubDescription: "Night Shift mit einem Klick ein- oder ausschalten und die Farbtemperatur einstellen",
        toggle: "Night Shift jetzt",
        toggleCaption: "Bleibt bis morgen früh an oder bis dein Zeitplan es ausschaltet.",
        strength: "Farbtemperatur",
        lessWarm: "Weniger warm",
        moreWarm: "Wärmer",
        schedule: "Zeitplan in den Systemeinstellungen",
        unsupported: "Dieser Mac unterstützt Night Shift nicht."
    )

    static let fr = NightShiftStrings(
        title: "Night Shift",
        hubDescription: "Activez ou désactivez Night Shift et réglez sa chaleur en un clic",
        toggle: "Night Shift maintenant",
        toggleCaption: "Reste actif jusqu’à demain matin ou jusqu’à ce que votre programme l’arrête.",
        strength: "Chaleur",
        lessWarm: "Moins chaud",
        moreWarm: "Plus chaud",
        schedule: "Programmer dans Réglages Système",
        unsupported: "Ce Mac ne prend pas en charge Night Shift."
    )

    static let it = NightShiftStrings(
        title: "Night Shift",
        hubDescription: "Attiva o disattiva Night Shift e regola il colore con un clic",
        toggle: "Night Shift ora",
        toggleCaption: "Resta attivo fino a domattina o finché la programmazione non lo spegne.",
        strength: "Temperatura colore",
        lessWarm: "Meno caldo",
        moreWarm: "Più caldo",
        schedule: "Programma in Impostazioni di Sistema",
        unsupported: "Questo Mac non supporta Night Shift."
    )

    static let ja = NightShiftStrings(
        title: "Night Shift",
        hubDescription: "Night Shiftのオン/オフと色温度をワンクリックで",
        toggle: "今すぐNight Shift",
        toggleCaption: "明日の朝まで、またはスケジュールがオフにするまでオンのままです。",
        strength: "色温度",
        lessWarm: "暖かさ控えめ",
        moreWarm: "より暖かく",
        schedule: "システム設定でスケジュール",
        unsupported: "このMacはNight Shiftに対応していません。"
    )

    static let ko = NightShiftStrings(
        title: "Night Shift",
        hubDescription: "Night Shift를 한 번에 켜고 끄고 색온도를 조절",
        toggle: "지금 Night Shift",
        toggleCaption: "내일 아침까지 또는 일정이 끌 때까지 켜져 있습니다.",
        strength: "색온도",
        lessWarm: "덜 따뜻하게",
        moreWarm: "더 따뜻하게",
        schedule: "시스템 설정에서 일정",
        unsupported: "이 Mac은 Night Shift를 지원하지 않습니다."
    )

    static let uk = NightShiftStrings(
        title: "Night Shift",
        hubDescription: "Вмикайте Night Shift і змінюйте теплоту в один клік",
        toggle: "Night Shift зараз",
        toggleCaption: "Працює до ранку або доки його не вимкне розклад.",
        strength: "Теплота",
        lessWarm: "Менш теплий",
        moreWarm: "Тепліший",
        schedule: "Розклад у Системних параметрах",
        unsupported: "Цей Mac не підтримує Night Shift."
    )

    static let zhHans = NightShiftStrings(
        title: "夜览",
        hubDescription: "一键开关夜览并调整色温",
        toggle: "立即开启夜览",
        toggleCaption: "会保持开启到明天早上，或直到你的定时将其关闭。",
        strength: "色温",
        lessWarm: "较不暖",
        moreWarm: "较暖",
        schedule: "在系统设置中设定时间",
        unsupported: "这台 Mac 不支持夜览。"
    )

    static let zhTW = NightShiftStrings(
        title: "夜覽",
        hubDescription: "一鍵開關夜覽並調整色溫",
        toggle: "立即開啟夜覽",
        toggleCaption: "會保持開啟到明天早上，或直到你的排程將其關閉。",
        strength: "色溫",
        lessWarm: "較不暖",
        moreWarm: "較暖",
        schedule: "在系統設定中設定排程",
        unsupported: "這部 Mac 不支援夜覽。"
    )

    static let zhHK = zhTW
}
