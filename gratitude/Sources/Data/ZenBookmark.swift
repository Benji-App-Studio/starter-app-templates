import Foundation
import SwiftData

/// A Daily Zen card the person bookmarked.
@Model
final class ZenBookmark {
    /// "quote-12", "letter-3": the card's kind and index, so a card is saved once.
    @Attribute(.unique) var key: String
    var text: String
    var author: String
    var savedAt: Date

    init(key: String, text: String, author: String) {
        self.key = key
        self.text = text
        self.author = author
        self.savedAt = .now
    }
}
