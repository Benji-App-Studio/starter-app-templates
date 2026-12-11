import SwiftData

/// Deletes every SwiftData record the app keeps: rounds, workouts, self-checks and achievements.
enum DataReset {
    static func deleteAll(in context: ModelContext) {
        try? context.delete(model: GameResult.self)
        try? context.delete(model: WorkoutDay.self)
        try? context.delete(model: TestResult.self)
        try? context.delete(model: AchievementUnlock.self)
        try? context.save()
    }
}
