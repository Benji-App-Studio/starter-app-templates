import Foundation

struct ArticleSection: Hashable, Sendable {
    /// Nil for the opening paragraph.
    let heading: String?
    let body: String
}
