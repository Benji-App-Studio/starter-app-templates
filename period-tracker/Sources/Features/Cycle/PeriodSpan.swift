import Foundation

/// A run of consecutive period days, first to last (both included).
struct PeriodSpan: Hashable, Sendable {
    let start: Date
    let end: Date

    var length: Int { DayKey.days(from: start, to: end) + 1 }

    func contains(_ day: Date) -> Bool {
        let key = DayKey.of(day)
        return key >= start && key <= end
    }
}
