import Foundation

/// What the Learn page shows: everything, one category, or the saved shelf.
enum LearnFilter: Hashable {
    case all
    case category(ArticleCategory)
    case saved
}
