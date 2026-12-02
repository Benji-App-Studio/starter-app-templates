import Foundation
import SwiftData

/// A monthly limit for one category. A limit of 0 means "no limit" and still counts as set.
@Model
final class CategoryBudget {
    var categoryID: String
    var limitCents: Int
    /// Keeps the rows in category order, which the proration's tie-break relies on.
    var position: Int

    init(categoryID: String, limitCents: Int, position: Int) {
        self.categoryID = categoryID
        self.limitCents = limitCents
        self.position = position
    }

    var limit: CategoryLimit { CategoryLimit(categoryID: categoryID, limitCents: limitCents) }
}
