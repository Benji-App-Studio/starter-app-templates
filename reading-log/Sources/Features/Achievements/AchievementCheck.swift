import Foundation

/// Works out which badges the library has earned and unlocks the new ones.
enum AchievementCheck {
    static func value(for measure: Achievement.Measure, books: [Book], stats: ReadingStats) -> Int {
        switch measure {
        case .sessions: stats.sessions.count
        case .books: books.count
        case .notes: books.reduce(0) { $0 + $1.notes.count }
        case .words: books.reduce(0) { $0 + $1.notes(of: .word).count }
        case .hours: stats.totalSeconds / 3600
        case .finished: books.filter { $0.status == .finished }.count
        case .streak: stats.longestStreak
        case .rated: books.filter { $0.rating > 0 }.count
        case .longSession: stats.sessions.contains { $0.seconds >= 3600 } ? 1 : 0
        case .lateSession: stats.sessions.contains { Calendar.current.component(.hour, from: $0.date) >= 22 } ? 1 : 0
        case .earlySession: stats.sessions.contains { Calendar.current.component(.hour, from: $0.date) < 7 } ? 1 : 0
        }
    }

    /// Unlocks every badge that is now earned, pays its leaves and returns the new ones.
    @discardableResult
    static func unlockEarned(books: [Book], sessions: [ReadingSession], model: AppModel) -> [Achievement] {
        let stats = ReadingStats(sessions: sessions, frozenDays: model.frozenDays)
        var fresh: [Achievement] = []
        for achievement in AchievementsConfig.all where model.unlocked[achievement.id] == nil {
            if value(for: achievement.measure, books: books, stats: stats) >= achievement.goal {
                model.unlocked[achievement.id] = .now
                model.leaves += AchievementsConfig.reward
                fresh.append(achievement)
            }
        }
        return fresh
    }
}
