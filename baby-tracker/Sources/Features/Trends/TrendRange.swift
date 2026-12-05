import Foundation

enum TrendRange: Int, CaseIterable, Identifiable {
    case day = 1, week = 7, twoWeeks = 14

    var id: Int { rawValue }
    var title: String { "\(rawValue)d" }

    /// The days in this range ending today, oldest first.
    func days(endingAt end: Date = .now, offset: Int = 0) -> [Date] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: end)
        return (0..<rawValue).reversed().compactMap { calendar.date(byAdding: .day, value: -($0 + offset * rawValue), to: today) }
    }
}
