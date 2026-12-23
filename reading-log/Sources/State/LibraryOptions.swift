import Foundation

/// The library's "Options" sheet: sort order, layout and what to hide.
nonisolated struct LibraryOptions: Codable, Hashable, Sendable {
    var sort: LibrarySort = .added
    var reversed = false
    var showsGrid = false
    var hidesFinished = false
    var hidesUnstarted = false
    var hidesAbandoned = false
    var shelf: ShelfFilter = .all

    @MainActor func apply(to books: [Book]) -> [Book] {
        let visible = books.filter { book in
            guard shelf.includes(book) else { return false }
            // A shelf picked on purpose always shows its own books.
            if case .status = shelf { return true }
            switch book.status {
            case .finished: return !hidesFinished
            case .toRead: return !hidesUnstarted
            case .abandoned: return !hidesAbandoned
            case .reading: return true
            }
        }
        let sorted = visible.sorted { a, b in
            switch sort {
            case .added: a.addedAt > b.addedAt
            case .started: (a.startedAt ?? .distantPast) > (b.startedAt ?? .distantPast)
            case .finished: (a.finishedAt ?? .distantPast) > (b.finishedAt ?? .distantPast)
            case .title: a.title.localizedCaseInsensitiveCompare(b.title) == .orderedAscending
            case .author: a.author.localizedCaseInsensitiveCompare(b.author) == .orderedAscending
            }
        }
        return reversed ? sorted.reversed() : sorted
    }
}
