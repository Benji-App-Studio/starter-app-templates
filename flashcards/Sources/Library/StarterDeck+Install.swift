import Foundation
import SwiftData

extension StarterDeck {
    /// Adds a copy of this deck to the person's library and returns it.
    @discardableResult
    func install(in context: ModelContext, sortIndex: Int) -> Deck {
        let algorithm = Algorithm.general
        let deck = Deck(name: title, emoji: emoji, artName: art, libraryID: id, sortIndex: sortIndex,
                        frontLanguage: frontLanguage, backLanguage: backLanguage, algorithm: algorithm)
        context.insert(deck)
        CardImporter.add(cards, to: deck)
        return deck
    }
}
