import Foundation

/// Which shelf the library is showing.
nonisolated enum ShelfFilter: Hashable, Codable, Sendable {
    case all
    case status(BookStatus)
    case custom(String)

    var title: String {
        switch self {
        case .all: "All Books"
        case let .status(status): status.title
        case let .custom(name): name
        }
    }

    @MainActor func includes(_ book: Book) -> Bool {
        switch self {
        case .all: true
        case let .status(status): book.status == status
        case let .custom(name): book.shelves.contains(name)
        }
    }
}
