import Foundation

/// One category's share of a month.
struct BreakdownItem: Identifiable {
    var id: String { category.id }
    let category: SpendingCategory
    let cents: Int
    /// Position in `SpendingCategory.all`, so equal amounts keep category order.
    let order: Int

    /// The categories that spent anything, biggest first.
    static func make(from summary: PeriodSummary) -> [BreakdownItem] {
        SpendingCategory.all.enumerated()
            .map { offset, category in
                BreakdownItem(category: category, cents: summary.spentByCategory[category.id] ?? 0, order: offset)
            }
            .filter { $0.cents > 0 }
            .sorted { lhs, rhs in lhs.cents != rhs.cents ? lhs.cents > rhs.cents : lhs.order < rhs.order }
    }
}
