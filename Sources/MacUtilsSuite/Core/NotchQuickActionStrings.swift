// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

/// The island's quick actions on a running clock and on a long recording.
struct NotchQuickActionStrings {
    /// Takes a duration, such as "5 minutes".
    let addTime: String
    let startAgain: String
    let back15: String
    let forward15: String

    static func localized(_ language: AppLanguage) -> NotchQuickActionStrings {
        switch language {
        case .enUS:
            return .init(addTime: "Add %@", startAgain: "Start again",
                         back15: "Back 15 seconds", forward15: "Forward 15 seconds")
        case .nl:
            return .init(addTime: "%@ toevoegen", startAgain: "Opnieuw starten",
                         back15: "15 seconden terug", forward15: "15 seconden vooruit")
        case .ptBR:
            return .init(addTime: "Adicionar %@", startAgain: "Iniciar de novo",
                         back15: "Voltar 15 segundos", forward15: "Avançar 15 segundos")
        case .es:
            return .init(addTime: "Añadir %@", startAgain: "Iniciar de nuevo",
                         back15: "Retroceder 15 segundos", forward15: "Avanzar 15 segundos")
        case .ca:
            return .init(addTime: "Afegeix %@", startAgain: "Torna a començar",
                         back15: "Retrocedeix 15 segons", forward15: "Avança 15 segons")
        case .sk:
            return .init(addTime: "Pridať %@", startAgain: "Spustiť znova",
                         back15: "O 15 sekúnd späť", forward15: "O 15 sekúnd dopredu")
        case .cs:
            return .init(addTime: "Přidat %@", startAgain: "Spustit znovu",
                         back15: "O 15 sekund zpět", forward15: "O 15 sekund vpřed")
        case .de:
            return .init(addTime: "%@ hinzufügen", startAgain: "Erneut starten",
                         back15: "15 Sekunden zurück", forward15: "15 Sekunden vor")
        case .fr:
            return .init(addTime: "Ajouter %@", startAgain: "Recommencer",
                         back15: "Reculer de 15 secondes", forward15: "Avancer de 15 secondes")
        case .it:
            return .init(addTime: "Aggiungi %@", startAgain: "Avvia di nuovo",
                         back15: "Indietro di 15 secondi", forward15: "Avanti di 15 secondi")
        case .ru:
            return .init(addTime: "Добавить %@", startAgain: "Запустить снова",
                         back15: "Назад на 15 секунд", forward15: "Вперёд на 15 секунд")
        case .tr:
            return .init(addTime: "%@ ekle", startAgain: "Yeniden başlat",
                         back15: "15 saniye geri", forward15: "15 saniye ileri")
        case .ja:
            return .init(addTime: "%@を追加", startAgain: "もう一度開始",
                         back15: "15秒戻る", forward15: "15秒進む")
        case .ko:
            return .init(addTime: "%@ 추가", startAgain: "다시 시작",
                         back15: "15초 뒤로", forward15: "15초 앞으로")
        case .zhHans:
            return .init(addTime: "增加%@", startAgain: "再次开始",
                         back15: "后退15秒", forward15: "前进15秒")
        case .zhTW:
            return .init(addTime: "增加%@", startAgain: "再次開始",
                         back15: "倒轉15秒", forward15: "快轉15秒")
        case .zhHK:
            return .init(addTime: "增加%@", startAgain: "再次開始",
                         back15: "後退15秒", forward15: "前進15秒")
        case .uk:
            return .init(addTime: "Додати %@", startAgain: "Запустити знову",
                         back15: "Назад на 15 секунд", forward15: "Вперед на 15 секунд")
        }
    }
}
