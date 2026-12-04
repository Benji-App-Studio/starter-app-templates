import Foundation

/// Gathers every day something was done, for `Streak`.
enum StreakSource {
    static func days(checkIns: [CheckIn], journals: [JournalEntry], logs: [RoutineLog], tests: [TestRecord]) -> [Date] {
        checkIns.map(\.date)
            + journals.map(\.date)
            + logs.filter { $0.count > 0 }.map(\.day)
            + tests.compactMap(\.completedAt)
    }
}
