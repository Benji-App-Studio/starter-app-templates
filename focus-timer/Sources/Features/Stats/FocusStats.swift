import Foundation

/// Day, week and streak numbers from the saved sessions. Days are local calendar days and a
/// session counts on the day it ended, as in the original template.
struct FocusStats {
    private let totals: [Date: DailyTotal]
    private let calendar: Calendar

    init(sessions: [FocusSession], calendar: Calendar = .current) {
        self.calendar = calendar
        var totals: [Date: DailyTotal] = [:]
        for session in sessions {
            let day = calendar.startOfDay(for: session.endedAt)
            totals[day, default: DailyTotal(day: day)].minutes += session.minutes
            totals[day, default: DailyTotal(day: day)].sessions += 1
        }
        self.totals = totals
    }

    func total(on date: Date) -> DailyTotal {
        let day = calendar.startOfDay(for: date)
        return totals[day] ?? DailyTotal(day: day)
    }

    /// The seven days of the week that contains `date`, Monday first.
    func weekDays(containing date: Date) -> [Date] {
        let today = calendar.startOfDay(for: date)
        // `weekday` is 1 for Sunday; Monday-first offset from it.
        let offset = (calendar.component(.weekday, from: today) + 5) % 7
        guard let monday = calendar.date(byAdding: .day, value: -offset, to: today) else { return [today] }
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: monday) }
    }

    func weekMinutes(containing date: Date) -> Int {
        weekDays(containing: date).reduce(0) { $0 + total(on: $1).minutes }
    }

    /// Consecutive days with at least one finished session, counting back from today. Today
    /// without a session yet does not break the streak until it ends.
    func streak(endingOn date: Date) -> Int {
        var cursor = calendar.startOfDay(for: date)
        if total(on: cursor).sessions == 0, let yesterday = calendar.date(byAdding: .day, value: -1, to: cursor) {
            cursor = yesterday
        }
        var streak = 0
        while total(on: cursor).sessions > 0, let previous = calendar.date(byAdding: .day, value: -1, to: cursor) {
            streak += 1
            cursor = previous
        }
        return streak
    }

    /// The top of the week chart's axis: the busiest day rounded up to a multiple of 30 minutes,
    /// never less than 30.
    static func axisTop(for minutes: [Int]) -> Int {
        let peak = max(minutes.max() ?? 0, 30)
        return Int((Double(peak) / 30).rounded(.up)) * 30
    }
}
