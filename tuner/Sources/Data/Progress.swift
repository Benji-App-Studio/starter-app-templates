import Foundation

/// Reads lesson and game records into what the screens show: best stars, the practice streak and
/// the week strip. Pure, so it works on whatever the `@Query`s return.
enum Progress {
    /// Best stars per lesson id.
    static func lessonStars(_ completions: [LessonCompletion]) -> [String: Int] {
        completions.reduce(into: [:]) { best, item in
            best[item.lessonID] = max(best[item.lessonID] ?? 0, item.stars)
        }
    }

    /// Best stars per "set-level" key.
    static func levelStars(_ results: [GameResult]) -> [String: Int] {
        results.reduce(into: [:]) { best, item in
            let key = levelKey(set: item.setID, level: item.level)
            best[key] = max(best[key] ?? 0, item.stars)
        }
    }

    static func levelKey(set: Int, level: Int) -> String { "\(set)-\(level)" }

    /// Days with a finished lesson or game level.
    static func practiceDays(_ completions: [LessonCompletion], _ results: [GameResult], calendar: Calendar = .current) -> Set<Date> {
        Set(completions.map { calendar.startOfDay(for: $0.completedAt) } + results.map { calendar.startOfDay(for: $0.playedAt) })
    }

    /// Days in a row ending today, or ending yesterday if today has no practice yet.
    static func streak(days: Set<Date>, today: Date = .now, calendar: Calendar = .current) -> Int {
        var day = calendar.startOfDay(for: today)
        if !days.contains(day) {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: day), days.contains(yesterday) else { return 0 }
            day = yesterday
        }
        var count = 0
        while days.contains(day) {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return count
    }

    /// Monday to Sunday of this week, each with whether it had practice.
    static func week(days: Set<Date>, today: Date = .now, calendar: Calendar = .current) -> [(date: Date, practiced: Bool)] {
        var monday = calendar
        monday.firstWeekday = 2
        guard let start = monday.dateInterval(of: .weekOfYear, for: today)?.start else { return [] }
        return (0..<7).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: start) else { return nil }
            return (date, days.contains(calendar.startOfDay(for: date)))
        }
    }
}
