import Foundation

/// Stars, level and streak, all counted from saved data so they can never drift.
/// 5 stars per fast that reached its goal, 1 per day the water goal, step goal or meal log was met.
struct Achievements: Equatable {
    let stars: Int
    let streak: Int
    let longestStreak: Int
    let totalHours: Int
    let completedFasts: Int

    static let starsPerLevel = 50

    var level: Int { stars / Self.starsPerLevel + 1 }
    var levelProgress: Double { Double(stars % Self.starsPerLevel) / Double(Self.starsPerLevel) }
    var starsToNextLevel: Int { Self.starsPerLevel - stars % Self.starsPerLevel }

    init(fasts: [Fast], logs: [DayLog], meals: [MealEntry], profile: Profile, now: Date = .now) {
        let totals = Totals(fasts: fasts, now: now)
        let streaks = Streaks(fasts: fasts, now: now)
        let mealDays = Set(meals.map { FastCalendar.dayNumber($0.date) })
        let waterDays = logs.filter { $0.waterMilliliters >= profile.waterGoalMl }.count
        let stepDays = logs.filter { $0.steps >= profile.stepGoal }.count
        completedFasts = totals.completed
        stars = totals.completed * 5 + waterDays + stepDays + mealDays.count
        streak = streaks.current
        longestStreak = streaks.longest
        let running = fasts.first(where: \.isRunning).map { $0.duration(at: now) / 3600 } ?? 0
        totalHours = Int(totals.totalHours + running)
    }
}
