import Foundation

/// The sums behind the bakery book, worked out from the finished sessions.
struct BakeryLog {
    let sessions: [FocusSession]
    var now = Date.now
    var calendar = Calendar.current

    struct Day: Identifiable {
        let date: Date
        let minutes: Int
        var id: Date { date }
    }

    struct Share: Identifiable {
        let tag: String
        let minutes: Int
        var id: String { tag }
    }

    var totalMinutes: Int { Self.minutes(sessions) }

    var today: [FocusSession] {
        sessions.filter { calendar.isDate($0.endedAt, inSameDayAs: now) }
    }

    /// Days in a row with a batch, up to today. A day that has only just begun doesn't break it.
    var streak: Int {
        let days = Set(sessions.map { calendar.startOfDay(for: $0.endedAt) })
        var day = calendar.startOfDay(for: now)
        if !days.contains(day) { day = before(day) }
        var count = 0
        while days.contains(day) {
            count += 1
            day = before(day)
        }
        return count
    }

    /// The seven days of a week. 0 is this week, -1 the one before.
    func week(_ offset: Int) -> [Day] {
        let start = weekStart(offset)
        return (0..<7).compactMap { index in
            guard let date = calendar.date(byAdding: .day, value: index, to: start) else { return nil }
            return Day(date: date, minutes: Self.minutes(sessions.filter { calendar.isDate($0.endedAt, inSameDayAs: date) }))
        }
    }

    /// A week's sessions, newest first.
    func sessions(inWeek offset: Int) -> [FocusSession] {
        let start = weekStart(offset)
        let end = calendar.date(byAdding: .day, value: 7, to: start) ?? start
        return sessions.filter { $0.endedAt >= start && $0.endedAt < end }.sorted { $0.endedAt > $1.endedAt }
    }

    /// Minutes per tag, most first.
    static func shares(of sessions: [FocusSession]) -> [Share] {
        Dictionary(grouping: sessions, by: \.tag)
            .map { Share(tag: $0.key, minutes: minutes($0.value)) }
            .sorted { ($0.minutes, $1.tag) > ($1.minutes, $0.tag) }
    }

    static func minutes(_ sessions: [FocusSession]) -> Int {
        sessions.reduce(0) { $0 + $1.minutes }
    }

    /// "45M", "1H 20M".
    static func length(_ minutes: Int) -> String {
        let hours = minutes / 60
        let rest = minutes % 60
        if hours == 0 { return "\(rest)M" }
        return rest == 0 ? "\(hours)H" : "\(hours)H \(rest)M"
    }

    private func weekStart(_ offset: Int) -> Date {
        let this = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? calendar.startOfDay(for: now)
        return calendar.date(byAdding: .day, value: offset * 7, to: this) ?? this
    }

    private func before(_ day: Date) -> Date {
        calendar.date(byAdding: .day, value: -1, to: day) ?? .distantPast
    }
}
