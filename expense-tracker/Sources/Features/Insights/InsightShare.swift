import Foundation

/// One category's total in a period, for the donut and its list.
struct InsightShare: Identifiable {
    let id: UUID
    let name: String
    let symbol: String
    let colorIndex: Int
    let amount: Double
    let count: Int

    /// Uncategorized transactions are gathered under one share.
    private static let otherID = UUID()

    static func make(entries: [Entry], period: Period, kind: CategoryKind) -> [InsightShare] {
        let wanted: EntryKind = kind == .expense ? .expense : .income
        let rows = entries.filter { $0.kind == wanted && period.contains($0.date) }
        return Dictionary(grouping: rows) { $0.category?.id ?? otherID }
            .map { id, group in
                let category = group.first?.category
                return InsightShare(id: id, name: category?.name ?? "Uncategorized", symbol: category?.symbol ?? "tag",
                                    colorIndex: category?.colorIndex ?? 7, amount: group.reduce(0) { $0 + $1.amount },
                                    count: group.count)
            }
            .sorted { $0.amount > $1.amount }
    }
}
