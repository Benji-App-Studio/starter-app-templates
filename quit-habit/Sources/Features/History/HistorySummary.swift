import Foundation

/// The numbers History shows, worked out once per render from the attempts and cravings.
struct HistorySummary {
    static let chartDays = 7
    /// How many of the latest cravings the list shows.
    static let recentLimit = 8

    let totals: Savings
    let longest: TimeInterval
    let days: [DayCount]
    let recentCravings: [Craving]

    init(attempts: [Attempt], cravings: [Craving], now: Date, calendar: Calendar = .current) {
        let savings = attempts.map { $0.savings(at: now) }
        totals = savings.reduce(.zero, +)
        longest = savings.map(\.elapsed).max() ?? 0

        let today = calendar.startOfDay(for: now)
        let firstDay = calendar.date(byAdding: .day, value: -(Self.chartDays - 1), to: today) ?? today
        let recent = cravings.filter { $0.createdAt >= firstDay }
        recentCravings = recent
        days = (0..<Self.chartDays).map { offset in
            let start = calendar.date(byAdding: .day, value: offset, to: firstDay) ?? firstDay
            let end = calendar.date(byAdding: .day, value: 1, to: start) ?? start
            return DayCount(
                day: start,
                count: recent.count { $0.createdAt >= start && $0.createdAt < end },
                isToday: offset == Self.chartDays - 1
            )
        }
    }

    var peak: Int { days.map(\.count).max() ?? 0 }

    /// "9 this week. Most on Tuesday, 3. Today 1."
    var chartSummary: String {
        let total = days.reduce(0) { $0 + $1.count }
        let busiest = days.max { $0.count < $1.count }
        let today = days.last?.count ?? 0
        guard let busiest, busiest.count > 0 else { return "None this week." }
        let weekday = busiest.day.formatted(.dateTime.weekday(.wide))
        return "\(total) this week. Most on \(weekday), \(busiest.count). Today \(today)."
    }
}
