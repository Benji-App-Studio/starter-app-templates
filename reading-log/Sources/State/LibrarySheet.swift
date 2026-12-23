import Foundation

/// A sheet any library screen can ask for. `MainView` presents it.
enum LibrarySheet: Identifiable {
    case addBook
    case edit(Book)
    case finish(Book)
    case manualSession(Book)
    case shelfSelect
    case options
    case endGoal(Book)

    var id: String {
        switch self {
        case .addBook: "add"
        case let .edit(book): "edit-\(book.persistentModelID.hashValue)"
        case let .finish(book): "finish-\(book.persistentModelID.hashValue)"
        case let .manualSession(book): "manual-\(book.persistentModelID.hashValue)"
        case .shelfSelect: "shelves"
        case .options: "options"
        case let .endGoal(book): "goal-\(book.persistentModelID.hashValue)"
        }
    }
}
