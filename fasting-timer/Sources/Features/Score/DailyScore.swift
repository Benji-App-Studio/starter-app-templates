import Foundation

/// Today's score out of 100 from five parts. Each part shows on the Score tab with its share.
struct DailyScore: Equatable {
    struct Part: Identifiable, Equatable {
        let id: String
        let title: String
        let symbol: String
        let points: Int
        let maximum: Int
        let detail: String
    }

    let parts: [Part]

    var total: Int { parts.reduce(0) { $0 + $1.points } }

    init(fasts: [Fast], log: DayLog?, meals: [MealEntry], weights: [WeightEntry], profile: Profile, now: Date = .now) {
        let today = FastCalendar.dayNumber(now)
        let fastProgress = fasts
            .filter { $0.isRunning || $0.endedAt.map { FastCalendar.dayNumber($0) } == today }
            .map { $0.progress(at: now) }
            .max() ?? 0
        let water = log?.waterMilliliters ?? 0
        let steps = log?.steps ?? 0
        let mealsToday = meals.filter { FastCalendar.dayNumber($0.date) == today }.count
        let weekAgo = now.addingTimeInterval(-7 * 24 * 3600)
        let weighed = weights.contains { $0.date >= weekAgo }

        func points(_ share: Double, of maximum: Int) -> Int { Int((min(share, 1) * Double(maximum)).rounded()) }

        parts = [
            Part(id: "fast", title: "Fasting", symbol: "timer", points: points(fastProgress, of: 30), maximum: 30,
                 detail: "\(Int(fastProgress * 100))% of today's fast"),
            Part(id: "water", title: "Water", symbol: "drop.fill", points: points(Double(water) / Double(profile.waterGoalMl), of: 20), maximum: 20,
                 detail: "\(water.formatted()) of \(profile.waterGoalMl.formatted()) ml"),
            Part(id: "steps", title: "Steps", symbol: "figure.walk", points: points(Double(steps) / Double(profile.stepGoal), of: 20), maximum: 20,
                 detail: "\(steps.formatted()) of \(profile.stepGoal.formatted())"),
            Part(id: "meals", title: "Meals logged", symbol: "fork.knife", points: points(Double(mealsToday) / Double(max(profile.mealsPerDay, 1)), of: 15), maximum: 15,
                 detail: "\(mealsToday) of \(profile.mealsPerDay)"),
            Part(id: "weight", title: "Weigh-in this week", symbol: "scalemass", points: weighed ? 15 : 0, maximum: 15,
                 detail: weighed ? "Done" : "Not yet"),
        ]
    }
}
