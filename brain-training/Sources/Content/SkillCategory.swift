import SwiftUI

/// The six skills a game trains. Each has a fixed colour that reads on both page colours and on
/// the midnight game board.
enum SkillCategory: String, CaseIterable, Identifiable, Sendable {
    case memory, speed, attention, maths, words, logic

    var id: String { rawValue }

    var title: String {
        switch self {
        case .memory: "Memory"
        case .speed: "Speed"
        case .attention: "Attention"
        case .maths: "Maths"
        case .words: "Words"
        case .logic: "Logic"
        }
    }

    var symbol: String {
        switch self {
        case .memory: "square.grid.3x3.fill"
        case .speed: "bolt.fill"
        case .attention: "eye.fill"
        case .maths: "plus.forwardslash.minus"
        case .words: "textformat.abc"
        case .logic: "puzzlepiece.fill"
        }
    }

    /// The clay emblem for this skill, in its own colour.
    var emblem: String { "skill-\(rawValue)" }

    var color: Color {
        switch self {
        case .memory: Color(light: 0x6E55F0, dark: 0x8F7BFF)
        case .speed: Color(light: 0xE84A50, dark: 0xFF6E73)
        case .attention: Color(light: 0x0F9B8C, dark: 0x2DD4BF)
        case .maths: Color(light: 0x2F74E0, dark: 0x5B9BFF)
        case .words: Color(light: 0xD63A87, dark: 0xF472B6)
        case .logic: Color(light: 0xD98400, dark: 0xFBBF24)
        }
    }

    /// The tile fill behind a game's art.
    var soft: Color {
        switch self {
        case .memory: Color(light: 0xECE7FF, dark: 0x2D2766)
        case .speed: Color(light: 0xFFE4E3, dark: 0x4A2337)
        case .attention: Color(light: 0xDDF6F1, dark: 0x173F48)
        case .maths: Color(light: 0xDFEBFF, dark: 0x1E3366)
        case .words: Color(light: 0xFDE3F0, dark: 0x4A2150)
        case .logic: Color(light: 0xFFF0D2, dark: 0x45361F)
        }
    }

    /// The onboarding answer this skill maps to ("Which areas would you like to improve?").
    var areaTitle: String {
        switch self {
        case .memory: "Memory"
        case .speed: "Reaction speed"
        case .attention: "Focus"
        case .maths: "Maths"
        case .words: "Language"
        case .logic: "Problem solving"
        }
    }

    /// The library tile: a deep shade of the skill colour, the same in both appearances, so white
    /// text on it stays readable.
    var tile: Color {
        switch self {
        case .memory: Color(light: 0x5B43D6, dark: 0x5B43D6)
        case .speed: Color(light: 0xC8323F, dark: 0xC8323F)
        case .attention: Color(light: 0x0B7A6D, dark: 0x0B7A6D)
        case .maths: Color(light: 0x2563D0, dark: 0x2563D0)
        case .words: Color(light: 0xC22B78, dark: 0xC22B78)
        case .logic: Color(light: 0xA65800, dark: 0xA65800)
        }
    }

    /// The tile fill, a little deeper towards the bottom.
    var tileGradient: LinearGradient {
        LinearGradient(colors: [tile, tile.mix(with: .black, by: 0.18)], startPoint: .top, endPoint: .bottom)
    }
}
