import Foundation
import SwiftData

/// A shelf the reader made ("Wishlist", "Book club"). The four status shelves are not stored;
/// they come from `BookStatus`.
@Model
final class Shelf {
    var name: String
    var createdAt: Date

    init(name: String, createdAt: Date = .now) {
        self.name = name
        self.createdAt = createdAt
    }
}
