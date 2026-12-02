import Foundation
import SwiftData

/// One logged expense. Amounts are whole cents, so sums never drift.
@Model
final class Expense {
    var amountCents: Int
    var categoryID: String
    var note: String
    var spentAt: Date

    init(amountCents: Int, categoryID: String, note: String, spentAt: Date) {
        self.amountCents = amountCents
        self.categoryID = categoryID
        self.note = note
        self.spentAt = spentAt
    }

    var category: SpendingCategory { SpendingCategory.byID(categoryID) }

    /// The note when there is one, otherwise the category.
    var title: String { note.isEmpty ? category.label : note }
}

extension Expense: SpendRecord {}
