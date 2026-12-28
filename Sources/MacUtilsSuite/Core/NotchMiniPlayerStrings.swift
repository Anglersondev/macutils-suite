// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

struct NotchMiniPlayerStrings {
    let title: String
    let videoOnly: String
    let wholePage: String
    let larger: String
    let smaller: String
    let addressHint: String
    let collapse: String
    let expand: String

    static func localized(_ language: AppLanguage) -> Self {
        switch language {
        case .enUS: return Self(title: "Mini player", videoOnly: "Show only the video", wholePage: "Show the whole page",
                                larger: "Larger", smaller: "Smaller", addressHint: "Type or paste a link",
                          collapse: "Fold", expand: "Unfold")
        case .nl: return Self(title: "Minispeler", videoOnly: "Alleen de video tonen", wholePage: "Hele pagina tonen",
                              larger: "Groter", smaller: "Kleiner", addressHint: "Typ of plak een link",
                          collapse: "Inklappen", expand: "Uitklappen")
        case .ptBR: return Self(title: "Mini player", videoOnly: "Mostrar só o vídeo", wholePage: "Mostrar a página inteira",
                                larger: "Aumentar", smaller: "Diminuir", addressHint: "Digite ou cole um link",
                          collapse: "Recolher", expand: "Expandir")
        case .es: return Self(title: "Minirreproductor", videoOnly: "Mostrar solo el video", wholePage: "Mostrar toda la página",
                              larger: "Más grande", smaller: "Más pequeño", addressHint: "Escribe o pega un enlace",
                          collapse: "Contraer", expand: "Expandir")
        case .ca: return Self(title: "Minireproductor", videoOnly: "Mostra només el vídeo", wholePage: "Mostra tota la pàgina",
                              larger: "Més gran", smaller: "Més petit", addressHint: "Escriu o enganxa un enllaç",
                          collapse: "Contreu", expand: "Expandeix")
        case .sk: return Self(title: "Miniprehrávač", videoOnly: "Zobraziť iba video", wholePage: "Zobraziť celú stránku",
                              larger: "Väčšie", smaller: "Menšie", addressHint: "Zadajte alebo vložte odkaz",
                          collapse: "Zbaliť", expand: "Rozbaliť")
        case .cs: return Self(title: "Minipřehrávač", videoOnly: "Zobrazit jen video", wholePage: "Zobrazit celou stránku",
                              larger: "Větší", smaller: "Menší", addressHint: "Zadejte nebo vložte odkaz",
                          collapse: "Sbalit", expand: "Rozbalit")
        case .de: return Self(title: "Mini-Player", videoOnly: "Nur das Video zeigen", wholePage: "Ganze Seite zeigen",
                              larger: "Größer", smaller: "Kleiner", addressHint: "Link eingeben oder einsetzen",
                          collapse: "Einklappen", expand: "Ausklappen")
        case .fr: return Self(title: "Mini-lecteur", videoOnly: "Afficher seulement la vidéo", wholePage: "Afficher toute la page",
                              larger: "Agrandir", smaller: "Réduire", addressHint: "Saisissez ou collez un lien",
                          collapse: "Replier", expand: "Déplier")
        case .it: return Self(title: "Mini player", videoOnly: "Mostra solo il video", wholePage: "Mostra tutta la pagina",
                              larger: "Più grande", smaller: "Più piccolo", addressHint: "Scrivi o incolla un link",
                          collapse: "Comprimi", expand: "Espandi")
        case .ru: return Self(title: "Мини-плеер", videoOnly: "Показать только видео", wholePage: "Показать всю страницу",
                              larger: "Увеличить", smaller: "Уменьшить", addressHint: "Введите или вставьте ссылку",
                          collapse: "Свернуть", expand: "Развернуть")
        case .tr: return Self(title: "Mini oynatıcı", videoOnly: "Yalnızca videoyu göster", wholePage: "Tüm sayfayı göster",
                              larger: "Büyüt", smaller: "Küçült", addressHint: "Bağlantı yazın veya yapıştırın",
                          collapse: "Daralt", expand: "Genişlet")
        case .ja: return Self(title: "ミニプレーヤー", videoOnly: "動画だけを表示", wholePage: "ページ全体を表示",
                              larger: "大きくする", smaller: "小さくする", addressHint: "リンクを入力またはペースト",
                          collapse: "折りたたむ", expand: "展開")
        case .ko: return Self(title: "미니 플레이어", videoOnly: "동영상만 보기", wholePage: "전체 페이지 보기",
                              larger: "크게", smaller: "작게", addressHint: "링크 입력 또는 붙여넣기",
                          collapse: "접기", expand: "펼치기")
        case .zhHans: return Self(title: "迷你播放器", videoOnly: "仅显示视频", wholePage: "显示整个页面",
                                  larger: "放大", smaller: "缩小", addressHint: "输入或粘贴链接",
                          collapse: "收起", expand: "展开")
        case .zhTW, .zhHK: return Self(title: "迷你播放器", videoOnly: "只顯示影片", wholePage: "顯示整個頁面",
                                       larger: "放大", smaller: "縮小", addressHint: "輸入或貼上連結",
                          collapse: "收合", expand: "展開")
        case .uk: return Self(title: "Мініпрогравач", videoOnly: "Показати лише відео", wholePage: "Показати всю сторінку",
                              larger: "Збільшити", smaller: "Зменшити", addressHint: "Введіть або вставте посилання",
                          collapse: "Згорнути", expand: "Розгорнути")
        }
    }
}
