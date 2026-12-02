import Foundation

/// One point on the mood line: a day (or a week's last day), and its mean score if anything was logged.
struct TrendPoint: Identifiable, Hashable {
    let day: String
    let score: Double?

    var id: String { day }

    /// Daily points for 7 and 30 days; ninety days read better as weekly means.
    static func points(for checkIns: [CheckIn], range: TrendRange, today: String) -> [TrendPoint] {
        let byDay = Dictionary(checkIns.map { ($0.day, Double($0.score)) }, uniquingKeysWith: { first, _ in first })
        let days = (0..<range.days).map { DayKey.adding($0 - range.days + 1, to: today) }
        guard range == .quarter else {
            return days.map { TrendPoint(day: $0, score: byDay[$0]) }
        }
        return stride(from: 0, to: days.count, by: 7).map { start in
            let week = Array(days[start..<min(start + 7, days.count)])
            let scores = week.compactMap { byDay[$0] }
            let mean = scores.isEmpty ? nil : scores.reduce(0, +) / Double(scores.count)
            return TrendPoint(day: week[week.count - 1], score: mean)
        }
    }
}
