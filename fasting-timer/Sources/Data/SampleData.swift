import Foundation
import SwiftData

/// Two weeks of plausible data for App Store screenshots and demos: fasts, weigh-ins, meals and
/// daily logs. Settings shows the row in debug builds only. Yesterday and the five days before it
/// reach their goal, so the streak reads 6.
enum SampleData {
    /// Days ago the fast ended, hours fasted, plan.
    private static let rows: [(daysAgo: Int, hours: Double, protocolID: String)] = [
        (1, 16.4, "16:8"), (2, 17.1, "16:8"), (3, 16.0, "16:8"), (4, 18.3, "18:6"),
        (5, 16.6, "16:8"), (6, 16.2, "16:8"), (7, 13.2, "16:8"), (9, 16.8, "16:8"),
        (10, 14.5, "14:10"), (11, 16.1, "16:8"), (13, 15.9, "16:8"), (14, 16.3, "16:8"),
    ]

    private static let meals: [(slot: MealSlot, name: String, kcal: Int, carbs: Double, protein: Double, fat: Double)] = [
        (.breakfast, "Greek yoghurt with berries", 290, 32, 18, 9),
        (.lunch, "Salmon grain bowl", 520, 48, 34, 20),
        (.snacks, "Apple and almonds", 210, 22, 5, 12),
        (.dinner, "Lemon herb chicken", 610, 35, 52, 26),
    ]

    static func load(into context: ModelContext, startHour: Int, profile: Profile, now: Date = .now) {
        let calendar = Calendar.current
        for row in rows {
            guard let day = calendar.date(byAdding: .day, value: -row.daysAgo - 1, to: now),
                  let startedAt = calendar.date(bySettingHour: startHour, minute: 10 + (row.daysAgo % 4) * 7, second: 0, of: day)
            else { continue }
            let endedAt = startedAt.addingTimeInterval(row.hours * 3600 + Double(row.daysAgo % 3) * 4 * 60)
            let plan = FastingProtocol.with(id: row.protocolID)
            context.insert(Fast(protocolID: plan.id, goalHours: plan.fastHours, startedAt: startedAt, endedAt: endedAt))
        }
        // A weigh-in every other day, drifting down toward the goal.
        for daysAgo in stride(from: 14, through: 0, by: -2) {
            guard let date = calendar.date(byAdding: .day, value: -daysAgo, to: now) else { continue }
            let kilograms = profile.startWeightKg - Double(14 - daysAgo) * 0.15 + (daysAgo % 4 == 0 ? 0.2 : 0)
            context.insert(WeightEntry(date: date, kilograms: (kilograms * 10).rounded() / 10))
        }
        // Meals and trackers for today and the three days before.
        for daysAgo in 0...3 {
            guard let day = calendar.date(byAdding: .day, value: -daysAgo, to: now) else { continue }
            for (index, meal) in meals.enumerated() where daysAgo > 0 || index < 2 {
                let date = calendar.date(bySettingHour: 8 + index * 4, minute: 15, second: 0, of: day) ?? day
                context.insert(MealEntry(date: date, slot: meal.slot, name: meal.name, kilocalories: meal.kcal,
                                         carbs: meal.carbs, protein: meal.protein, fat: meal.fat, isFavorite: index == 1))
            }
            let log = DayLogs.log(for: day, in: context)
            log.waterMilliliters = daysAgo == 0 ? 1250 : profile.waterGoalMl
            log.steps = daysAgo == 0 ? 4300 : profile.stepGoal + 600
            log.habits = daysAgo == 0 ? [HabitsConfig.habits[0].id] : HabitsConfig.habits.prefix(3).map(\.id)
        }
        try? context.save()
    }
}
