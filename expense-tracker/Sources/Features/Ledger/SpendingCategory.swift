import Foundation

/// A spending category. Edit labels, symbols and weights here; budgets, the add sheet and the
/// report follow. `tint` indexes `Theme.categoryTints`.
nonisolated struct SpendingCategory: Identifiable, Hashable, Sendable {
    let id: String
    let label: String
    /// SF Symbol shown in rows and on the category strip.
    let symbol: String
    let tint: Int
    /// Share of the monthly budget before the onboarding answer shifts it, in percent.
    let weight: Double

    static let all: [SpendingCategory] = [
        SpendingCategory(id: "food", label: "Food & drink", symbol: "fork.knife", tint: 0, weight: 20),
        SpendingCategory(id: "groceries", label: "Groceries", symbol: "cart", tint: 1, weight: 15),
        SpendingCategory(id: "transport", label: "Transport", symbol: "car", tint: 2, weight: 10),
        SpendingCategory(id: "shopping", label: "Shopping", symbol: "bag", tint: 3, weight: 15),
        SpendingCategory(id: "bills", label: "Bills", symbol: "doc.text", tint: 4, weight: 20),
        SpendingCategory(id: "fun", label: "Going out", symbol: "ticket", tint: 5, weight: 10),
        SpendingCategory(id: "health", label: "Health", symbol: "heart", tint: 6, weight: 5),
        SpendingCategory(id: "other", label: "Other", symbol: "ellipsis.circle", tint: 7, weight: 5),
    ]

    /// Unknown ids fall back to "Other", so an old row never breaks a screen.
    static func byID(_ id: String) -> SpendingCategory {
        all.first { $0.id == id } ?? all[all.count - 1]
    }
}
