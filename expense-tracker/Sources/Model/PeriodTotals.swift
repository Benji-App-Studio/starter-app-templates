import Foundation

/// What Home's Summary shows for one period.
struct PeriodTotals {
    var income = 0.0
    var expenses = 0.0
    var balance: Double { income - expenses }
    /// Spent per category id, expenses only.
    var spentByCategory: [UUID: Double] = [:]
    /// Earned per category id, income only.
    var earnedByCategory: [UUID: Double] = [:]

    init(entries: [Entry], period: Period) {
        for entry in entries where period.contains(entry.date) {
            switch entry.kind {
            case .expense:
                expenses += entry.amount
                if let id = entry.category?.id { spentByCategory[id, default: 0] += entry.amount }
            case .income:
                income += entry.amount
                if let id = entry.category?.id { earnedByCategory[id, default: 0] += entry.amount }
            case .transfer:
                break
            }
        }
    }
}
