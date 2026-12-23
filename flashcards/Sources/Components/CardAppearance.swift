import SwiftUI

/// How a deck's cards look: preset, font design, size and alignment.
struct CardAppearance: Equatable {
    var style: CardStyle = .classic
    var font: CardFont = .system
    var size: Double = 28
    var centered = true

    init(style: CardStyle = .classic, font: CardFont = .system, size: Double = 28, centered: Bool = true) {
        self.style = style
        self.font = font
        self.size = size
        self.centered = centered
    }

    init(deck: Deck) {
        self.init(style: deck.style, font: deck.font, size: deck.textSize, centered: deck.centered)
    }
}
