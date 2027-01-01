import Foundation

/// An amount under one category, or under none.
struct CategoryTotal: Identifiable {
    let category: Category?
    let amount: Double

    var id: UUID { category?.id ?? Self.noneID }
    var name: String { category?.name ?? "No category" }
    var symbol: String { category?.symbol ?? "tag" }
    var colorIndex: Int { category?.colorIndex ?? 7 }

    static let noneID = UUID()

    /// The sums with their categories, largest first.
    static func rows(_ amounts: [UUID: Double], _ categories: [Category], without: Double) -> [CategoryTotal] {
        var rows = categories.compactMap { category in
            amounts[category.id].map { CategoryTotal(category: category, amount: $0) }
        }
        if without > 0 { rows.append(CategoryTotal(category: nil, amount: without)) }
        return rows.sorted { $0.amount > $1.amount }
    }
}
