import Foundation
import SwiftData

/// Hearting a line from anywhere outside the feed.
enum FavoriteActions {
    static func toggle(id: String, text: String, favorites: [Favorite], in context: ModelContext) {
        if let existing = favorites.first(where: { $0.affirmationID == id }) {
            context.delete(existing)
        } else {
            context.insert(Favorite(affirmationID: id, text: text))
        }
    }
}
