import Foundation
import SwiftData

/// The practice streak: days in a row with a few lines read, ending today or yesterday.
enum Streaks {
    static func isDone(_ day: PracticeDay) -> Bool {
        day.lines >= PracticeDay.linesForADay
    }

    static func current(_ days: [PracticeDay], now: Date = .now, calendar: Calendar = .current) -> Int {
        let done = Set(days.filter(isDone).map { calendar.startOfDay(for: $0.day) })
        var cursor = calendar.startOfDay(for: now)
        if !done.contains(cursor) {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: cursor) else { return 0 }
            cursor = yesterday
        }
        var count = 0
        while done.contains(cursor) {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = previous
        }
        return count
    }

    static func doneToday(_ days: [PracticeDay], now: Date = .now, calendar: Calendar = .current) -> Bool {
        days.contains { calendar.isDate($0.day, inSameDayAs: now) && isDone($0) }
    }

    /// Monday to Sunday of the current week.
    static func week(_ days: [PracticeDay], now: Date = .now) -> [StreakDay] {
        var calendar = Calendar.current
        calendar.firstWeekday = 2
        let done = Set(days.filter(isDone).map { calendar.startOfDay(for: $0.day) })
        guard let start = calendar.dateInterval(of: .weekOfYear, for: now)?.start else { return [] }
        let labels = ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
        return labels.indices.compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: start) else { return nil }
            return StreakDay(label: labels[offset], isDone: done.contains(date), isToday: calendar.isDate(date, inSameDayAs: now))
        }
    }

    /// Adds lines read to today. Returns true when this call is what completed the day.
    @discardableResult
    static func record(lines: Int, in context: ModelContext, now: Date = .now) -> Bool {
        let start = Calendar.current.startOfDay(for: now)
        let descriptor = FetchDescriptor<PracticeDay>(predicate: #Predicate { $0.day == start })
        let today: PracticeDay
        if let existing = try? context.fetch(descriptor).first {
            today = existing
        } else {
            today = PracticeDay(day: start)
            context.insert(today)
        }
        let wasDone = isDone(today)
        today.lines += lines
        return !wasDone && isDone(today)
    }

    /// The next commitment offered after the current one: 3, 7, 14, 30 days.
    static func nextGoal(after streak: Int) -> Int {
        [3, 7, 14, 30, 60, 100].first { $0 > streak } ?? streak + 30
    }
}

struct StreakDay: Identifiable, Hashable {
    var id: String { label }
    let label: String
    let isDone: Bool
    let isToday: Bool
}
