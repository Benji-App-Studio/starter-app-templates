import Foundation
import SwiftData

/// Saves achievements the records have earned and returns the new ones, for the banner.
enum AchievementCenter {
    @discardableResult
    static func evaluate(in context: ModelContext, at date: Date = .now) -> [Achievement] {
        let facts = ProgressFacts(
            results: (try? context.fetch(FetchDescriptor<GameResult>())) ?? [],
            workouts: (try? context.fetch(FetchDescriptor<WorkoutDay>())) ?? [],
            tests: (try? context.fetch(FetchDescriptor<TestResult>())) ?? []
        )
        let unlocked = Set(((try? context.fetch(FetchDescriptor<AchievementUnlock>())) ?? []).map(\.achievementID))
        let new = Achievement.allCases.filter { facts.earned.contains($0) && !unlocked.contains($0.rawValue) }
        for achievement in new {
            context.insert(AchievementUnlock(achievement, at: date))
        }
        try? context.save()
        return new
    }
}
