import Foundation
import SwiftData

/// Five habits with a few months of check-ins, for screenshots and for seeing populated screens.
/// Reached from Settings › Development in debug builds only.
enum SampleData {
    private struct Sample {
        let name: String
        let symbol: String
        let days: Set<Int>
        let reminder: ClockTime?
        let ageDays: Int
        let consistency: Double
    }

    private static let samples: [Sample] = [
        Sample(name: "Drink a glass of water", symbol: "drop.fill", days: Weekdays.everyDay, reminder: ClockTime(hour: 7, minute: 30), ageDays: 120, consistency: 0.92),
        Sample(name: "Walk 20 minutes", symbol: "figure.walk", days: Weekdays.everyDay, reminder: ClockTime(hour: 18, minute: 30), ageDays: 95, consistency: 0.78),
        Sample(name: "Read ten pages", symbol: "book.fill", days: Weekdays.everyDay, reminder: ClockTime(hour: 21, minute: 0), ageDays: 60, consistency: 0.85),
        Sample(name: "Plan the day", symbol: "pencil.line", days: Weekdays.workdays, reminder: ClockTime(hour: 8, minute: 0), ageDays: 45, consistency: 0.7),
        Sample(name: "Five quiet minutes", symbol: "leaf.fill", days: Weekdays.everyDay, reminder: nil, ageDays: 20, consistency: 0.95),
    ]

    /// Replaces all habits with the samples and returns their reminder plans.
    static func load(in context: ModelContext) -> [ReminderPlan] {
        HabitActions.deleteAll(in: context)
        let today = DayMath.startOfDay(.now)
        var plans: [ReminderPlan] = []

        for (index, sample) in samples.enumerated() {
            let habit = Habit(
                name: sample.name,
                symbol: sample.symbol,
                days: sample.days,
                reminder: sample.reminder,
                createdAt: DayMath.addDays(today, -sample.ageDays)
            )
            context.insert(habit)

            for offset in stride(from: sample.ageDays, through: 1, by: -1) {
                let date = DayMath.addDays(today, -offset)
                // Recent days are kept clean so the current streaks read well.
                let recent = offset <= 6
                if sample.days.contains(DayMath.weekday(date)),
                   recent || noise(Double(index * 1000 + offset)) < sample.consistency {
                    habit.completions.append(Completion(day: DayMath.dayKey(date)))
                }
            }
            // Two habits already done today, so Today shows a day in progress rather than an empty ring.
            if index < 2, sample.days.contains(DayMath.weekday(today)) {
                habit.completions.append(Completion(day: DayMath.dayKey(today)))
            }
            plans.append(habit.reminderPlan)
        }
        try? context.save()
        return plans
    }

    /// Deterministic pseudo-random in 0..<1, so the sample looks the same on every load.
    private static func noise(_ seed: Double) -> Double {
        let x = sin(seed * 12.9898) * 43758.5453
        return x - x.rounded(.down)
    }
}
