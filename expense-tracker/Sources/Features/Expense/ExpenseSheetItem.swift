import Foundation

/// What the expense sheet opens on: a new expense, or an existing one to edit. The values are copied
/// when the sheet opens, so nothing reads the model again after it has been deleted.
struct ExpenseSheetItem: Identifiable {
    let id = UUID()
    let expense: Expense?
    let amountCents: Int
    let categoryID: String?
    let note: String
    let spentAt: Date?

    init(expense: Expense? = nil) {
        self.expense = expense
        amountCents = expense?.amountCents ?? 0
        categoryID = expense?.categoryID
        note = expense?.note ?? ""
        spentAt = expense?.spentAt
    }
}
