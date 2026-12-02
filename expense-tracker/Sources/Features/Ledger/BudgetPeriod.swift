import Foundation

/// One budget month: `[start, end)`, starting on `startDay` of each month (clamped to short months).
/// This is the only place that decides which month a moment belongs to.
nonisolated struct BudgetPeriod: Hashable, Sendable {
    let start: Date
    let end: Date
    let startDay: Int

    /// Start days offered in Settings.
    static let startDays = [1, 15, 25]

    static let secondsPerDay: TimeInterval = 86_400

    static func containing(_ date: Date, startDay: Int) -> BudgetPeriod {
        let calendar = Calendar.current
        let parts = calendar.dateComponents([.year, .month], from: date)
        let year = parts.year ?? 2026
        var monthIndex = (parts.month ?? 1) - 1
        if date < monthStart(year: year, monthIndex: monthIndex, startDay: startDay) {
            monthIndex -= 1
        }
        return BudgetPeriod(
            start: monthStart(year: year, monthIndex: monthIndex, startDay: startDay),
            end: monthStart(year: year, monthIndex: monthIndex + 1, startDay: startDay),
            startDay: startDay
        )
    }

    /// Midnight on `startDay` of the month `monthIndex` months after January of `year`
    /// (negative and overflowing indexes roll into the neighbouring years).
    static func monthStart(year: Int, monthIndex: Int, startDay: Int) -> Date {
        let calendar = Calendar.current
        let january = calendar.date(from: DateComponents(year: year, month: 1, day: 1)) ?? .now
        let first = calendar.date(byAdding: .month, value: monthIndex, to: january) ?? january
        let daysInMonth = calendar.range(of: .day, in: .month, for: first)?.count ?? 30
        return calendar.date(byAdding: .day, value: min(startDay, daysInMonth) - 1, to: first) ?? first
    }

    /// The period `months` before (negative) or after this one.
    func shifted(by months: Int) -> BudgetPeriod {
        let parts = Calendar.current.dateComponents([.year, .month], from: start)
        let date = Self.monthStart(
            year: parts.year ?? 2026,
            monthIndex: (parts.month ?? 1) - 1 + months,
            startDay: startDay
        )
        return Self.containing(date, startDay: startDay)
    }

    var days: Int {
        Int((end.timeIntervalSince(start) / Self.secondsPerDay).rounded())
    }

    /// Days still to budget for, counting today. At least 1 while the period is running.
    func daysLeft(at now: Date) -> Int {
        if now >= end { return 0 }
        return max(1, Int((end.timeIntervalSince(now) / Self.secondsPerDay).rounded(.up)))
    }

    /// Zero-based day of the period that `date` falls on, clamped to the period.
    func dayIndex(of date: Date) -> Int {
        let calendar = Calendar.current
        let distance = calendar.startOfDay(for: date).timeIntervalSince(calendar.startOfDay(for: start))
        let index = Int((distance / Self.secondsPerDay).rounded())
        return min(max(0, index), days - 1)
    }

    func contains(_ date: Date) -> Bool {
        date >= start && date < end
    }

    var lastDay: Date {
        Calendar.current.date(byAdding: .day, value: -1, to: end) ?? end
    }

    /// "November" when the month starts on the 1st, otherwise "15 Nov – 14 Dec".
    var label: String {
        if startDay == 1 { return monthName }
        let short = Date.FormatStyle.dateTime.month(.abbreviated).day()
        return "\(start.formatted(short)) – \(lastDay.formatted(short))"
    }

    /// "Nov 1" and "Nov 30": the first and last day, for the labels under the runway.
    var edgeLabels: (start: String, end: String) {
        let short = Date.FormatStyle.dateTime.month(.abbreviated).day()
        return (start.formatted(short), lastDay.formatted(short))
    }

    /// "November": the month the period starts in.
    var monthName: String {
        start.formatted(.dateTime.month(.wide))
    }

    /// "Nov": the chart tick label.
    var shortLabel: String {
        start.formatted(.dateTime.month(.abbreviated))
    }

    /// "1st", "15th", "25th".
    static func ordinal(_ day: Int) -> String {
        let suffix = switch (day % 10, day % 100) {
        case (1, let tens) where tens != 11: "st"
        case (2, let tens) where tens != 12: "nd"
        case (3, let tens) where tens != 13: "rd"
        default: "th"
        }
        return "\(day)\(suffix)"
    }

    /// "Today", "Yesterday", or "Mon, 24 Nov".
    static func dayLabel(for date: Date, now: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDate(date, inSameDayAs: now) { return "Today" }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: now), calendar.isDate(date, inSameDayAs: yesterday) {
            return "Yesterday"
        }
        return date.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated))
    }
}
