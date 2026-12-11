import Foundation

/// Numbers the Plan and Progress tabs share, worked out from the session history.
struct ProgressStats {
    let sessions: [SessionRecord]
    private let calendar = Calendar.current

    init(sessions: [SessionRecord]) {
        self.sessions = sessions
    }

    /// Days with at least one Kegel session; these move the level.
    var kegelDays: Set<Date> {
        Set(sessions.filter { $0.routineKind == .kegel }.map { calendar.startOfDay(for: $0.date) })
    }

    /// Days with any session at all.
    var activeDays: Set<Date> {
        Set(sessions.map { calendar.startOfDay(for: $0.date) })
    }

    var level: Int {
        Program.level(forCompletedDays: kegelDays.count)
    }

    /// Days left until the next level, or nil at the top level.
    var daysToNextLevel: Int? {
        guard level < Program.maxLevel else { return nil }
        return level * Program.daysPerLevel - kegelDays.count
    }

    /// Consecutive active days ending today, or ending yesterday if today is still open.
    var streak: Int {
        let days = activeDays
        var day = calendar.startOfDay(for: .now)
        if !days.contains(day) {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: day) else { return 0 }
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

    var totalMinutes: Int {
        sessions.reduce(0) { $0 + $1.seconds } / 60
    }

    func sessions(on day: Date) -> [SessionRecord] {
        sessions.filter { calendar.isDate($0.date, inSameDayAs: day) }
    }

    /// Kegel slots (1–3) finished today.
    var slotsDoneToday: Set<Int> {
        Set(sessions(on: .now).filter { $0.routineKind == .kegel }.map(\.slot))
    }

    func isDoneToday(_ kind: RoutineKind) -> Bool {
        sessions(on: .now).contains { $0.routineKind == kind }
    }

    /// Minutes trained on each of the last seven days, oldest first.
    var lastWeek: [(day: Date, minutes: Double)] {
        let today = calendar.startOfDay(for: .now)
        return (0..<7).reversed().compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            let seconds = sessions(on: day).reduce(0) { $0 + $1.seconds }
            return (day, Double(seconds) / 60)
        }
    }
}
