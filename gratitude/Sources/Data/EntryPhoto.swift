import Foundation
import SwiftData

/// A photo attached to a journal entry, downsampled on import and stored outside the database file.
@Model
final class EntryPhoto {
    @Attribute(.externalStorage) var data: Data
    var order: Int
    var entry: JournalEntry?

    init(data: Data, order: Int) {
        self.data = data
        self.order = order
    }
}
