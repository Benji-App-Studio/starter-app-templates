import Foundation
import SwiftData

/// A folder of the person's own affirmations ("For You" in the Affirmations tab).
@Model
final class AffirmationFolder {
    var name: String
    /// Index into `Theme.Pastel.all` for the header.
    var tint: Int
    var createdAt: Date
    var playCount: Int
    @Relationship(deleteRule: .cascade, inverse: \FolderAffirmation.folder) var items: [FolderAffirmation] = []

    init(name: String, tint: Int = 5) {
        self.name = name
        self.tint = tint
        self.createdAt = .now
        self.playCount = 0
    }

    /// Newest first, as the folder grid shows them.
    var sortedItems: [FolderAffirmation] {
        items.sorted { $0.createdAt > $1.createdAt }
    }
}
