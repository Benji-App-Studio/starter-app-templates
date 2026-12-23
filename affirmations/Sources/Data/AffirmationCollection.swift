import Foundation
import SwiftData

/// A named group of saved lines, like "Morning" or "Before a big day".
@Model
final class AffirmationCollection {
    var id: UUID
    var name: String
    var createdAt: Date
    @Relationship(deleteRule: .cascade, inverse: \CollectionItem.collection)
    var items: [CollectionItem] = []

    init(name: String, createdAt: Date = .now) {
        id = UUID()
        self.name = name
        self.createdAt = createdAt
    }

    var countLabel: String {
        items.count == 1 ? "1 affirmation" : "\(items.count) affirmations"
    }

    func contains(_ affirmationID: String) -> Bool {
        items.contains { $0.affirmationID == affirmationID }
    }
}
