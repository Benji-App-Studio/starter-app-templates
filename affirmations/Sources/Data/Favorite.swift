import Foundation
import SwiftData

/// A line the person hearted. The text is stored as shown, so own lines and named lines keep.
@Model
final class Favorite {
    /// A library id, or "own:<uuid>" for one of the person's own lines.
    var affirmationID: String
    var text: String
    var createdAt: Date

    init(affirmationID: String, text: String, createdAt: Date = .now) {
        self.affirmationID = affirmationID
        self.text = text
        self.createdAt = createdAt
    }
}
