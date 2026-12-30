import Foundation
import SwiftData

/// Writes down the awards as they are earned.
enum AwardBook {
    /// Stores the awards these workouts reach for the first time, and returns them.
    static func record(for sessions: [WorkoutSession], workoutDays: Set<Int>, at date: Date, in context: ModelContext) -> [Award] {
        let earned = Set(((try? context.fetch(FetchDescriptor<EarnedAward>())) ?? []).map(\.award))
        let best = Streak.compute(workoutDates: sessions.map(\.startedAt), workoutDays: workoutDays, now: date).best
        let new = Award.allCases.filter {
            !earned.contains($0.rawValue) && $0.count(in: sessions, bestStreak: best) >= $0.goal
        }
        for award in new { context.insert(EarnedAward(award, at: date)) }
        return new
    }
}
