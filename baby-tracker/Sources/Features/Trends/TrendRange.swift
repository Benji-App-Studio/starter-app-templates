import Foundation

enum TrendRange: Int, CaseIterable, Identifiable {
    case day = 1, week = 7, twoWeeks = 14

    var id: Int { rawValue }
    var title: String { "\(rawValue)d" }
    var longTitle: String { self == .day ? "1 day" : "\(rawValue) days" }

    /// "the previous 14 days", "yesterday by this time".
    var previousPhrase: String { self == .day ? "yesterday by this time" : "the previous \(rawValue) days" }

    /// The days in this range ending on `today`, oldest first.
    func days(endingAt today: Date, offset: Int = 0) -> [Date] {
        let calendar = Calendar.current
        return (0..<rawValue).reversed().compactMap { calendar.date(byAdding: .day, value: -($0 + offset * rawValue), to: today) }
    }
}
