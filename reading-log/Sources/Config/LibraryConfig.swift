import Foundation

/// Lists the library offers when a book is added by hand.
nonisolated enum LibraryConfig {
    static let genres = [
        "Fiction", "Non-fiction", "Fantasy", "Romance", "Mystery", "Science fiction", "Classics",
        "Biography", "Self-help", "History", "Young adult", "Poetry", "Other",
    ]
    /// Shelves every new library starts with, on top of the four status shelves.
    static let starterShelves = ["Wishlist"]
    /// Custom shelves a free account can make.
    static let freeShelfLimit = 2
}
