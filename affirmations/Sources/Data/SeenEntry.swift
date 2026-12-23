import Foundation
import SwiftData

/// A line that was on screen in the feed. History shows the latest ones.
@Model
final class SeenEntry {
    var affirmationID: String
    var text: String
    var seenAt: Date

    init(affirmationID: String, text: String, seenAt: Date = .now) {
        self.affirmationID = affirmationID
        self.text = text
        self.seenAt = seenAt
    }

    /// History keeps this many lines.
    static let limit = 150
}
