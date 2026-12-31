import Foundation
import SwiftData

extension StarterDeck {
    /// Adds a copy of this deck to the person's boxes and returns it. Reversed, the meaning comes first.
    @discardableResult
    func install(in context: ModelContext, sortIndex: Int, isReversed: Bool = false) -> Deck {
        let algorithm = Algorithm.general
        let deck = Deck(name: title, libraryID: id, sortIndex: sortIndex,
                        frontLanguage: isReversed ? backLanguage : frontLanguage,
                        backLanguage: isReversed ? frontLanguage : backLanguage, algorithm: algorithm)
        context.insert(deck)
        CardImporter.add(isReversed ? cards.map { CSVRow(front: $0.back, back: $0.front) } : cards, to: deck)
        return deck
    }
}
