import Foundation

/// One logged day for History.
struct DayTotal: Identifiable, Equatable {
    let day: Int
    let totals: Totals

    var id: Int { day }

    /// Totals per day, newest first. Days without logs are absent.
    static func group(_ logs: [FoodLog]) -> [DayTotal] {
        Dictionary(grouping: logs, by: \.day)
            .map { DayTotal(day: $0.key, totals: Totals($0.value)) }
            .sorted { $0.day > $1.day }
    }
}
