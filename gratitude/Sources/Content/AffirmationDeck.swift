import Foundation

/// A bundled set of affirmations, shown as a card in the Affirmations tab.
struct AffirmationDeck: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    /// The row the deck sits in, e.g. "Be kind to yourself".
    let section: String
    /// Cover illustration in the asset catalog.
    let art: String
    /// Index into `Theme.Pastel.all` for the card colour.
    let tint: Int
    let lines: [String]
    /// Free decks open without Premium.
    var isFree = false
}
