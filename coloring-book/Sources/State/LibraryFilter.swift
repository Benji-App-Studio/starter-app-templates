import Foundation

/// The chip selected at the top of the Library.
enum LibraryFilter: Hashable {
    case all
    case favorites
    case category(String)
}
