import Foundation
import SwiftData

/// An affirmation the person wrote themselves.
@Model
final class OwnAffirmation {
    var id: UUID
    var text: String
    var createdAt: Date

    init(text: String, createdAt: Date = .now) {
        id = UUID()
        self.text = text
        self.createdAt = createdAt
    }

    var affirmationID: String { "own:\(id.uuidString)" }
}
