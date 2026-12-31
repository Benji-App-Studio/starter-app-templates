import SwiftUI

/// The printed front of a deck's box: a clay picture on one flat color. The color is sampled from the
/// picture's own edge; the deck page and the study table are painted in shades of it.
nonisolated struct DeckCover: Identifiable, Hashable, Sendable {
    let id: String
    private let hex: UInt32
    /// Light covers are printed in a dark shade of their own color, the others in white.
    private let hasDarkInk: Bool

    private init(_ id: String, _ hex: UInt32, darkInk: Bool = false) {
        self.id = id
        self.hex = hex
        hasDarkInk = darkInk
    }

    var art: String { "cover-\(id)" }
    @MainActor var color: Color { Color(light: hex, dark: hex) }
    @MainActor var ink: Color { hasDarkInk ? shade : .white }
    /// The dark shade of the color, for ink on light covers and the inside of the box.
    @MainActor var shade: Color { Color(light: Self.mix(hex, 0x14101F, 0.76), dark: Self.mix(hex, 0x14101F, 0.76)) }

    /// The page behind cards of this deck: a little deeper than the cover by day, so the box stands out,
    /// and a deep shade of it at night.
    @MainActor var table: Color { Color(light: Self.mix(hex, 0x14101F, hasDarkInk ? 0.05 : 0.13), dark: Self.mix(hex, 0x111017, 0.72)) }
    @MainActor var onTable: Color { Color(light: hasDarkInk ? Self.mix(hex, 0x14101F, 0.8) : 0xFFFFFF, dark: 0xF4F2FB) }

    /// Fronts of the bundled decks, by the deck's id.
    static let library: [DeckCover] = [
        DeckCover("spanish", 0xDA4A32), DeckCover("french", 0x305ACF), DeckCover("german", 0xEBAB27, darkInk: true),
        DeckCover("italian", 0x40A56D), DeckCover("portuguese", 0x107A89), DeckCover("hiragana", 0xE78094, darkInk: true),
        DeckCover("capitals", 0x42A1E5, darkInk: true), DeckCover("flags", 0xF2C135, darkInk: true),
        DeckCover("states", 0x3B5C87), DeckCover("elements", 0x963C7A), DeckCover("body", 0xF68F62, darkInk: true),
        DeckCover("cell", 0xACC535, darkInk: true), DeckCover("space", 0x22244A), DeckCover("words", 0x6F52E9),
        DeckCover("math", 0x52C6A1, darkInk: true),
    ]

    /// Fronts a person can choose for a deck of their own.
    static let own: [DeckCover] = [
        DeckCover("books", 0x5C61BC), DeckCover("chat", 0xF87271, darkInk: true), DeckCover("exam", 0xD24280),
        DeckCover("medicine", 0x82CDAF, darkInk: true), DeckCover("law", 0x296446), DeckCover("code", 0x2D3750),
        DeckCover("history", 0xAC4231), DeckCover("nature", 0xDDA162, darkInk: true),
        DeckCover("music", 0x2FAFBC, darkInk: true), DeckCover("art", 0xBA9FDE, darkInk: true),
        DeckCover("cooking", 0xEFCA71, darkInk: true), DeckCover("travel", 0x88CCE6, darkInk: true),
        DeckCover("rainbow", 0x708FE9),
    ]

    static let standard = own[0]
    static let first = own[12]

    static func cover(id: String?) -> DeckCover? {
        guard let id else { return nil }
        return library.first { $0.id == id } ?? own.first { $0.id == id }
    }

    /// The nearest front for decks that were made with an emoji, before covers existed.
    static func cover(emoji: String) -> DeckCover {
        let id = switch emoji {
        case "🇪🇸": "spanish"
        case "🇫🇷": "french"
        case "🇩🇪": "german"
        case "🇮🇹": "italian"
        case "🇵🇹": "portuguese"
        case "🇯🇵": "hiragana"
        case "🧠", "🩺", "💊": "medicine"
        case "🌍", "✈️": "travel"
        case "🗣️": "chat"
        case "🎓", "⭐️": "exam"
        case "🔬", "⚗️", "🧬", "🌱": "nature"
        case "🎵": "music"
        case "🎨": "art"
        case "💻", "📈": "code"
        case "⚖️": "law"
        case "🏛️": "history"
        case "🍳": "cooking"
        case "🌈": "rainbow"
        default: "books"
        }
        return cover(id: id) ?? standard
    }

    private static func mix(_ a: UInt32, _ b: UInt32, _ amount: Double) -> UInt32 {
        [16, 8, 0].reduce(0) { result, shift in
            let (x, y) = (Double((a >> shift) & 0xFF), Double((b >> shift) & 0xFF))
            return result | UInt32((x + (y - x) * amount).rounded()) << UInt32(shift)
        }
    }
}

extension Deck {
    /// The front the person chose, else the bundled deck's own, else the nearest one to its old emoji.
    var cover: DeckCover {
        DeckCover.cover(id: coverID) ?? DeckCover.cover(id: libraryID) ?? DeckCover.cover(emoji: emoji)
    }
}
