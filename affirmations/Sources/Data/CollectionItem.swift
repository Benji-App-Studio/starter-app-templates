import Foundation
import SwiftData

/// One line inside a collection.
@Model
final class CollectionItem {
    var affirmationID: String
    var text: String
    var addedAt: Date
    var collection: AffirmationCollection?

    init(affirmationID: String, text: String, addedAt: Date = .now) {
        self.affirmationID = affirmationID
        self.text = text
        self.addedAt = addedAt
    }
}
