import Foundation
import SwiftData

@Model
final class Folder {
    var id: UUID
    var name: String
    var emoji: String
    var createdAt: Date
    var sortIndex: Int
    @Relationship(deleteRule: .nullify, inverse: \Deck.folder) var decks: [Deck] = []

    init(name: String, emoji: String = "📁", sortIndex: Int = 0) {
        id = UUID()
        self.name = name
        self.emoji = emoji
        createdAt = .now
        self.sortIndex = sortIndex
    }

    var liveDecks: [Deck] {
        decks.filter { !$0.isArchived }.sorted { $0.sortIndex < $1.sortIndex }
    }

    var subtitle: String {
        let count = liveDecks.count
        let today = liveDecks.reduce(0) { $0 + $1.cardsForToday().count }
        if count == 0 { return "No decks yet" }
        let decks = count == 1 ? "1 deck" : "\(count) decks"
        return today > 0 ? "\(decks) · Cards for today: \(today)" : decks
    }
}
