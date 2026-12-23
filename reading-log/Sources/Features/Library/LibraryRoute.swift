import Foundation

/// The screens pushed inside the My Books tab, besides a book's own page.
enum LibraryRoute: Hashable {
    case search
    case shelves
    case shelf(ShelfFilter)
    case notes(Book, NoteKind)
    case characters(Book)
    case sessions(Book)
}
