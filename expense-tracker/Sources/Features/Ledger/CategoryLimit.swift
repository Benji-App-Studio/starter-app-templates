import Foundation

/// A monthly limit for one category, in cents. 0 means "no limit" and still counts as set.
nonisolated struct CategoryLimit: Hashable, Sendable {
    let categoryID: String
    var limitCents: Int
}
