import Foundation
import SwiftData

/// What a deleted expense was, copied before the delete so Undo can write it back. The deleted
/// model itself is never read again.
struct DeletedExpense: Identifiable, Equatable {
    let id = UUID()
    let amountCents: Int
    let categoryID: String
    let note: String
    let spentAt: Date

    init(item: ExpenseSheetItem) {
        amountCents = item.amountCents
        categoryID = item.categoryID ?? SpendingCategory.all[SpendingCategory.all.count - 1].id
        note = item.note
        spentAt = item.spentAt ?? .now
    }

    /// The note when there is one, otherwise the category, like the row it came from.
    var title: String { note.isEmpty ? SpendingCategory.byID(categoryID).label : note }

    /// Writes the expense back as a new row.
    func restore(into context: ModelContext) throws {
        context.insert(Expense(amountCents: amountCents, categoryID: categoryID, note: note, spentAt: spentAt))
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }
}
