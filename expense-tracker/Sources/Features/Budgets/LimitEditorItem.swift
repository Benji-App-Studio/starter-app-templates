import Foundation

/// The category whose monthly limit the editor sheet is open on.
struct LimitEditorItem: Identifiable {
    var id: String { category.id }
    let category: SpendingCategory
    /// The limit as set for a whole month, not the prorated one.
    let monthlyLimitCents: Int
    let spentCents: Int
}
