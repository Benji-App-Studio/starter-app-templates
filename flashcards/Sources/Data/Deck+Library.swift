import Foundation
import SwiftData

extension ModelContext {
    /// The next sort position at the end of the Home list.
    func nextDeckIndex() -> Int {
        let decks = (try? fetch(FetchDescriptor<Deck>())) ?? []
        return (decks.map(\.sortIndex).max() ?? -1) + 1
    }

    func nextFolderIndex() -> Int {
        let folders = (try? fetch(FetchDescriptor<Folder>())) ?? []
        return (folders.map(\.sortIndex).max() ?? -1) + 1
    }

    func liveDeckCount() -> Int {
        (try? fetchCount(FetchDescriptor<Deck>(predicate: #Predicate { !$0.isArchived }))) ?? 0
    }

    func folderCount() -> Int {
        (try? fetchCount(FetchDescriptor<Folder>())) ?? 0
    }

    /// A copy of the deck with the same cards, with or without review progress.
    func duplicate(_ deck: Deck, keepProgress: Bool) -> Deck {
        let copy = Deck(name: "\(deck.name) copy", emoji: deck.emoji, artName: deck.artName, libraryID: nil,
                        sortIndex: nextDeckIndex(), frontLanguage: deck.frontLanguage,
                        backLanguage: deck.backLanguage, algorithm: deck.algorithm)
        copy.folder = deck.folder
        copy.shuffle = deck.shuffle
        copy.speakWholeCard = deck.speakWholeCard
        copy.autoplay = deck.autoplay
        copy.styleRaw = deck.styleRaw
        copy.fontRaw = deck.fontRaw
        copy.textSize = deck.textSize
        copy.centered = deck.centered
        insert(copy)
        for card in deck.cards.sorted(by: { $0.createdAt < $1.createdAt }) {
            let clone = Card(front: card.front, back: card.back, algorithm: deck.algorithm, createdAt: card.createdAt)
            if keepProgress {
                clone.reviewState = card.reviewState
                clone.lastReviewed = card.lastReviewed
                clone.lastGradeRaw = card.lastGradeRaw
                clone.isFrozen = card.isFrozen
            }
            copy.cards.append(clone)
        }
        return copy
    }
}
