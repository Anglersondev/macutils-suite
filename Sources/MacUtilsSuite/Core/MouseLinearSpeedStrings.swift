// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Anglerson

import Foundation

/// Explains the pointer speed shown while mouse acceleration is off.
enum MouseLinearSpeedStrings {
    static func caption(_ language: AppLanguage) -> String {
        switch language {
        case .enUS: return "Without acceleration, the pointer always moves in the same proportion as your hand. 1× is the mouse’s own movement."
        case .ptBR: return "Sem aceleração, o cursor anda sempre na mesma proporção da sua mão. 1× é o movimento original do mouse."
        case .nl: return "Zonder versnelling beweegt de aanwijzer altijd in dezelfde verhouding als je hand. 1× is de eigen beweging van de muis."
        case .tr: return "Hızlandırma olmadan işaretçi her zaman elinizle aynı oranda hareket eder. 1×, farenin kendi hareketidir."
        case .ru: return "Без ускорения указатель всегда движется пропорционально руке. 1× — собственное движение мыши."
        case .es: return "Sin aceleración, el puntero siempre se mueve en la misma proporción que tu mano. 1× es el movimiento propio del ratón."
        case .sk: return "Bez zrýchlenia sa kurzor pohybuje vždy v rovnakom pomere ako vaša ruka. 1× je vlastný pohyb myši."
        case .cs: return "Bez zrychlení se ukazatel pohybuje vždy ve stejném poměru jako vaše ruka. 1× je vlastní pohyb myši."
        case .de: return "Ohne Beschleunigung bewegt sich der Zeiger immer im gleichen Verhältnis wie deine Hand. 1× ist die eigene Bewegung der Maus."
        case .fr: return "Sans accélération, le pointeur se déplace toujours dans la même proportion que votre main. 1× correspond au mouvement d’origine de la souris."
        case .it: return "Senza accelerazione, il puntatore si muove sempre nella stessa proporzione della mano. 1× è il movimento originale del mouse."
        case .ja: return "加速なしでは、ポインタは常に手の動きと同じ割合で動きます。1×はマウス本来の動きです。"
        case .ko: return "가속이 없으면 포인터가 항상 손의 움직임과 같은 비율로 움직입니다. 1×는 마우스 본래의 움직임입니다."
        case .uk: return "Без прискорення вказівник завжди рухається пропорційно руці. 1× — власний рух миші."
        case .zhHans: return "关闭加速后，指针始终按与手部移动相同的比例移动。1× 是鼠标本身的移动速度。"
        case .zhTW: return "關閉加速後，游標會一直以與手部移動相同的比例移動。1× 是滑鼠本身的移動速度。"
        case .zhHK: return "關閉加速後，游標會一直以與手部移動相同的比例移動。1× 是滑鼠本身的移動速度。"
        case .ca: return "Sense acceleració, el punter sempre es mou en la mateixa proporció que la mà. 1× és el moviment propi del ratolí."
        }
    }
}
