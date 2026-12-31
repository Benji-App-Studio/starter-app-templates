import Foundation
import SwiftData

@Model
final class Deck {
    var id: UUID
    var name: String
    /// The icon of decks made before covers existed. New decks have a `coverID`.
    var emoji: String
    /// The box front the person chose. Nil for a bundled deck that keeps its own.
    var coverID: String?
    /// Set when the deck came from the bundled library.
    var libraryID: String?
    var createdAt: Date
    var sortIndex: Int
    var isArchived: Bool
    var folder: Folder?
    @Relationship(deleteRule: .cascade, inverse: \Card.deck) var cards: [Card] = []

    var algorithmRaw: String
    var shuffle: Bool
    var frontLanguage: String
    var backLanguage: String
    var speakWholeCard: Bool
    var autoplay: Bool
    var styleRaw: String
    var fontRaw: String
    var textSize: Double
    var centered: Bool

    init(name: String, coverID: String? = nil, libraryID: String? = nil,
         sortIndex: Int = 0, frontLanguage: String = "en-US", backLanguage: String = "en-US",
         algorithm: Algorithm = .general, createdAt: Date = .now) {
        id = UUID()
        self.name = name
        emoji = "📘"
        self.coverID = coverID
        self.libraryID = libraryID
        self.createdAt = createdAt
        self.sortIndex = sortIndex
        isArchived = false
        algorithmRaw = algorithm.rawValue
        shuffle = false
        self.frontLanguage = frontLanguage
        self.backLanguage = backLanguage
        speakWholeCard = false
        autoplay = false
        styleRaw = CardStyle.classic.rawValue
        fontRaw = CardFont.system.rawValue
        textSize = 28
        centered = true
    }

    var algorithm: Algorithm {
        get { Algorithm(rawValue: algorithmRaw) ?? .general }
        set { algorithmRaw = newValue.rawValue }
    }

    var style: CardStyle {
        get { CardStyle(rawValue: styleRaw) ?? .classic }
        set { styleRaw = newValue.rawValue }
    }

    var font: CardFont {
        get { CardFont(rawValue: fontRaw) ?? .system }
        set { fontRaw = newValue.rawValue }
    }

    var activeCards: [Card] { cards.filter { !$0.isFrozen } }

    /// Reviews due today, the oldest first, then the new cards in the order they were added.
    func cardsForToday(now: Date = .now) -> [Card] {
        let waiting = activeCards.filter { $0.isForToday(now: now) }
        let reviews = waiting.filter { $0.due != nil }.sorted { ($0.due ?? now) < ($1.due ?? now) }
        let new = waiting.filter { $0.due == nil }.sorted { $0.createdAt < $1.createdAt }
        return reviews + new
    }

    func count(_ status: LearningStatus) -> Int {
        cards.filter { $0.status(for: algorithm) == status }.count
    }

    var subtitle: String {
        if cards.isEmpty { return "No cards added yet" }
        let today = cardsForToday().count
        return today == 0 ? "No cards to learn" : "Cards for today: \(today)"
    }
}
