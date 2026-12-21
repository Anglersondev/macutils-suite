// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// Text for the side buttons a mouse sends as keys instead of clicks, and for
/// the two system permissions that path can be waiting on.
struct MouseHIDStrings {
    let backName: String
    let forwardName: String
    /// "Button that sends “F13”": %@ is the key the mouse presses.
    let sendsKeyFormat: String
    /// "Special button 1A2": %@ is the signal's number.
    let specialFormat: String
    let monitoringHint: String
    let monitoringAllow: String
    let postBlocked: String
    let openSettings: String

    /// What a HID-identified button is called in the list of mappings.
    func name(for usage: MouseHIDSupport.Usage) -> String {
        switch usage.page {
        case MouseHIDSupport.keyboardPage:
            let key = MouseHIDSupport.keyName(forUsage: usage.usage)
                ?? "0x" + String(usage.usage, radix: 16, uppercase: true)
            return String(format: sendsKeyFormat, key)
        default:
            if usage.usage == MouseHIDSupport.backUsage { return backName }
            if usage.usage == MouseHIDSupport.forwardUsage { return forwardName }
            return String(format: specialFormat, String(usage.usage, radix: 16, uppercase: true))
        }
    }

    static func localized(_ language: AppLanguage) -> MouseHIDStrings {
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

    static let enUS = MouseHIDStrings(
        backName: "Side button (Back)",
        forwardName: "Side button (Forward)",
        sendsKeyFormat: "Button that sends “%@”",
        specialFormat: "Special button %@",
        monitoringHint: "Button not detected? Some mice send their side buttons as keyboard keys. Allow Input Monitoring so MacUtils Suite can tell them apart from your keyboard.",
        monitoringAllow: "Allow…",
        postBlocked: "macOS is not letting MacUtils Suite press keys for you, so shortcuts will not fire. Allow it in System Settings › Privacy & Security.",
        openSettings: "Open Settings"
    )

    static let ptBR = MouseHIDStrings(
        backName: "Botão lateral (Voltar)",
        forwardName: "Botão lateral (Avançar)",
        sendsKeyFormat: "Botão que envia “%@”",
        specialFormat: "Botão especial %@",
        monitoringHint: "O botão não foi detectado? Alguns mouses enviam os botões laterais como teclas. Permita o Monitoramento de Entrada para o MacUtils Suite diferenciar o mouse do teclado.",
        monitoringAllow: "Permitir…",
        postBlocked: "O macOS não está deixando o MacUtils Suite pressionar teclas por você, então os atalhos não disparam. Permita em Ajustes do Sistema › Privacidade e Segurança.",
        openSettings: "Abrir Ajustes"
    )

    static let tr = MouseHIDStrings(
        backName: "Yan düğme (Geri)",
        forwardName: "Yan düğme (İleri)",
        sendsKeyFormat: "“%@” gönderen düğme",
        specialFormat: "Özel düğme %@",
        monitoringHint: "Düğme algılanmadı mı? Bazı fareler yan düğmelerini klavye tuşu olarak gönderir. MacUtils Suite’in bunları klavyenizden ayırabilmesi için Giriş İzleme’ye izin verin.",
        monitoringAllow: "İzin ver…",
        postBlocked: "macOS, MacUtils Suite’in sizin yerinize tuşlara basmasına izin vermiyor; bu yüzden kısayollar çalışmaz. Sistem Ayarları › Gizlilik ve Güvenlik bölümünden izin verin.",
        openSettings: "Ayarları Aç"
    )

    static let ru = MouseHIDStrings(
        backName: "Боковая кнопка (Назад)",
        forwardName: "Боковая кнопка (Вперёд)",
        sendsKeyFormat: "Кнопка, отправляющая «%@»",
        specialFormat: "Особая кнопка %@",
        monitoringHint: "Кнопка не определяется? Некоторые мыши отправляют боковые кнопки как клавиши клавиатуры. Разрешите «Мониторинг ввода», чтобы MacUtils Suite отличал их от клавиатуры.",
        monitoringAllow: "Разрешить…",
        postBlocked: "macOS не разрешает MacUtils Suite нажимать клавиши за вас, поэтому сочетания не срабатывают. Разрешите это в «Системных настройках» › «Конфиденциальность и безопасность».",
        openSettings: "Открыть настройки"
    )

    static let es = MouseHIDStrings(
        backName: "Botón lateral (Atrás)",
        forwardName: "Botón lateral (Adelante)",
        sendsKeyFormat: "Botón que envía “%@”",
        specialFormat: "Botón especial %@",
        monitoringHint: "¿No se detecta el botón? Algunos ratones envían los botones laterales como teclas. Permite la Monitorización de Entrada para que MacUtils Suite los distinga del teclado.",
        monitoringAllow: "Permitir…",
        postBlocked: "macOS no deja que MacUtils Suite pulse teclas por ti, así que los atajos no se activan. Permítelo en Ajustes del Sistema › Privacidad y seguridad.",
        openSettings: "Abrir Ajustes"
    )

    static let sk = MouseHIDStrings(
        backName: "Bočné tlačidlo (Späť)",
        forwardName: "Bočné tlačidlo (Dopredu)",
        sendsKeyFormat: "Tlačidlo, ktoré posiela „%@“",
        specialFormat: "Špeciálne tlačidlo %@",
        monitoringHint: "Tlačidlo sa nezistilo? Niektoré myši posielajú bočné tlačidlá ako klávesy. Povoľte Monitorovanie vstupu, aby ich MacUtils Suite odlíšil od klávesnice.",
        monitoringAllow: "Povoliť…",
        postBlocked: "macOS nedovoľuje aplikácii MacUtils Suite stláčať klávesy za vás, takže skratky sa nespustia. Povoľte to v Systémových nastaveniach › Súkromie a bezpečnosť.",
        openSettings: "Otvoriť nastavenia"
    )

    static let de = MouseHIDStrings(
        backName: "Seitentaste (Zurück)",
        forwardName: "Seitentaste (Vorwärts)",
        sendsKeyFormat: "Taste, die „%@“ sendet",
        specialFormat: "Sondertaste %@",
        monitoringHint: "Taste nicht erkannt? Manche Mäuse senden ihre Seitentasten als Tastaturtasten. Erlaube die Eingabeüberwachung, damit MacUtils Suite sie von deiner Tastatur unterscheiden kann.",
        monitoringAllow: "Erlauben …",
        postBlocked: "macOS lässt MacUtils Suite keine Tasten für dich drücken, daher lösen Kurzbefehle nicht aus. Erlaube es in Systemeinstellungen › Datenschutz & Sicherheit.",
        openSettings: "Einstellungen öffnen"
    )

    static let fr = MouseHIDStrings(
        backName: "Bouton latéral (Précédent)",
        forwardName: "Bouton latéral (Suivant)",
        sendsKeyFormat: "Bouton qui envoie « %@ »",
        specialFormat: "Bouton spécial %@",
        monitoringHint: "Bouton non détecté ? Certaines souris envoient leurs boutons latéraux comme des touches du clavier. Autorisez la Surveillance de l’entrée pour que MacUtils Suite les distingue de votre clavier.",
        monitoringAllow: "Autoriser…",
        postBlocked: "macOS ne laisse pas MacUtils Suite appuyer sur des touches à votre place, donc les raccourcis ne se déclenchent pas. Autorisez-le dans Réglages Système › Confidentialité et sécurité.",
        openSettings: "Ouvrir les réglages"
    )

    static let it = MouseHIDStrings(
        backName: "Pulsante laterale (Indietro)",
        forwardName: "Pulsante laterale (Avanti)",
        sendsKeyFormat: "Pulsante che invia “%@”",
        specialFormat: "Pulsante speciale %@",
        monitoringHint: "Pulsante non rilevato? Alcuni mouse inviano i pulsanti laterali come tasti della tastiera. Consenti il Monitoraggio input così MacUtils Suite può distinguerli dalla tastiera.",
        monitoringAllow: "Consenti…",
        postBlocked: "macOS non permette a MacUtils Suite di premere i tasti al posto tuo, quindi le abbreviazioni non partono. Consentilo in Impostazioni di Sistema › Privacy e sicurezza.",
        openSettings: "Apri Impostazioni"
    )

    static let ja = MouseHIDStrings(
        backName: "サイドボタン（戻る）",
        forwardName: "サイドボタン（進む）",
        sendsKeyFormat: "「%@」を送信するボタン",
        specialFormat: "特殊ボタン %@",
        monitoringHint: "ボタンが検出されませんか？一部のマウスはサイドボタンをキーボードのキーとして送信します。MacUtils Suite がキーボードと区別できるように、入力監視を許可してください。",
        monitoringAllow: "許可…",
        postBlocked: "macOS が MacUtils Suite によるキー入力を許可していないため、ショートカットは実行されません。システム設定 › プライバシーとセキュリティで許可してください。",
        openSettings: "設定を開く"
    )

    static let ko = MouseHIDStrings(
        backName: "측면 버튼(뒤로)",
        forwardName: "측면 버튼(앞으로)",
        sendsKeyFormat: "“%@”을(를) 보내는 버튼",
        specialFormat: "특수 버튼 %@",
        monitoringHint: "버튼이 감지되지 않나요? 일부 마우스는 측면 버튼을 키보드 키로 보냅니다. MacUtils Suite가 키보드와 구분할 수 있도록 입력 모니터링을 허용하세요.",
        monitoringAllow: "허용…",
        postBlocked: "macOS가 MacUtils Suite의 키 입력을 허용하지 않아 단축키가 실행되지 않습니다. 시스템 설정 › 개인정보 보호 및 보안에서 허용하세요.",
        openSettings: "설정 열기"
    )

    static let uk = MouseHIDStrings(
        backName: "Бічна кнопка (Назад)",
        forwardName: "Бічна кнопка (Вперед)",
        sendsKeyFormat: "Кнопка, що надсилає «%@»",
        specialFormat: "Особлива кнопка %@",
        monitoringHint: "Кнопку не виявлено? Деякі миші надсилають бічні кнопки як клавіші клавіатури. Дозвольте «Моніторинг введення», щоб MacUtils Suite відрізняв їх від клавіатури.",
        monitoringAllow: "Дозволити…",
        postBlocked: "macOS не дозволяє MacUtils Suite натискати клавіші за вас, тому скорочення не спрацьовують. Дозвольте це в «Системних параметрах» › «Приватність і безпека».",
        openSettings: "Відкрити параметри"
    )

    static let zhHans = MouseHIDStrings(
        backName: "侧键（后退）",
        forwardName: "侧键（前进）",
        sendsKeyFormat: "发送“%@”的按键",
        specialFormat: "特殊按键 %@",
        monitoringHint: "检测不到按键？有些鼠标会把侧键当作键盘按键发送。请允许“输入监控”，让 MacUtils Suite 能把它们与键盘区分开。",
        monitoringAllow: "允许…",
        postBlocked: "macOS 不允许 MacUtils Suite 代你按键，因此快捷键不会触发。请在“系统设置”›“隐私与安全性”中允许。",
        openSettings: "打开设置"
    )

    static let zhTW = MouseHIDStrings(
        backName: "側鍵（上一頁）",
        forwardName: "側鍵（下一頁）",
        sendsKeyFormat: "送出「%@」的按鍵",
        specialFormat: "特殊按鍵 %@",
        monitoringHint: "偵測不到按鍵？有些滑鼠會把側鍵當作鍵盤按鍵送出。請允許「輸入監控」，讓 MacUtils Suite 能將它們與鍵盤區分開來。",
        monitoringAllow: "允許⋯",
        postBlocked: "macOS 不允許 MacUtils Suite 代你按鍵，因此快速鍵不會觸發。請在「系統設定」›「隱私權與安全性」中允許。",
        openSettings: "打開設定"
    )

    static let zhHK = MouseHIDStrings(
        backName: "側鍵（上一頁）",
        forwardName: "側鍵（下一頁）",
        sendsKeyFormat: "送出「%@」的按鍵",
        specialFormat: "特殊按鍵 %@",
        monitoringHint: "偵測不到按鍵？有些滑鼠會把側鍵當作鍵盤按鍵送出。請允許「輸入監察」，讓 MacUtils Suite 能將它們與鍵盤區分開來。",
        monitoringAllow: "允許⋯",
        postBlocked: "macOS 不允許 MacUtils Suite 代你按鍵，因此快速鍵不會觸發。請在「系統設定」›「私隱與保安」中允許。",
        openSettings: "開啟設定"
    )
}
