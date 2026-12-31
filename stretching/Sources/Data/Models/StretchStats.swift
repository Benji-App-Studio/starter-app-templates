import Foundation

/// Totals and streaks worked out from sessions, for Activity, Home and achievements.
struct StretchStats {
    let sessions: [ClassSession]

    var points: Int { sessions.reduce(0) { $0 + $1.points } }
    var seconds: Int { sessions.reduce(0) { $0 + $1.seconds } }
    /// The sum of each class's whole minutes, so the total equals the rows under it.
    var minutes: Int { sessions.reduce(0) { $0 + $1.minutes } }
    var calories: Int { sessions.reduce(0) { $0 + $1.calories } }

    /// Sessions since a date, for the Week / Month / Year / All switch.
    func since(_ date: Date?) -> StretchStats {
        guard let date else { return self }
        return StretchStats(sessions: sessions.filter { $0.startedAt >= date })
    }

    /// Days in a row with at least one class, ending today or yesterday.
    var currentStreak: Int {
        let calendar = Calendar.current
        let days = Set(sessions.map { calendar.startOfDay(for: $0.startedAt) })
        var day = calendar.startOfDay(for: .now)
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

    /// The longest run of consecutive days ever.
    var bestStreak: Int {
        let calendar = Calendar.current
        let days = Set(sessions.map { calendar.startOfDay(for: $0.startedAt) }).sorted()
        var best = 0
        var run = 0
        var previous: Date?
        for day in days {
            if let previous, calendar.date(byAdding: .day, value: 1, to: previous) == day {
                run += 1
            } else {
                run = 1
            }
            best = max(best, run)
            previous = day
        }
        return best
    }

    /// Finished days of a program, by day number.
    func completedDays(of programID: String) -> Set<Int> {
        Set(sessions.compactMap { $0.programID == programID ? $0.programDay : nil })
    }

    func earned(_ kind: AchievementKind, photos: Int) -> Bool {
        switch kind {
        case .firstClass: !sessions.isEmpty
        case .threeDays: bestStreak >= 3
        case .sevenDays: bestStreak >= 7
        case .tenClasses: sessions.count >= 10
        case .hundredPoints: points >= 100
        case .firstPhoto: photos > 0
        case .programDone: Catalog.programs.contains { completedDays(of: $0.id).count >= $0.dayCount }
        case .fiftyClasses: sessions.count >= 50
        case .everyColor: Set(sessions.compactMap { Catalog.stretchClass($0.classID)?.category }).count == ClassCategory.allCases.count
        default: false
        }
    }
}
