import Foundation
import SwiftData

/// Six habits with a few months of logs and a month of moods, for screenshots and for seeing
/// populated screens. Reached from Settings › Development in debug builds only.
enum SampleData {
    private struct Sample {
        let preset: HabitPreset
        let days: Set<Int>
        let reminder: ClockTime?
        let ageDays: Int
        let consistency: Double
        var hidden = false
        var inGroup = false
    }

    private static let samples: [Sample] = [
        Sample(preset: HabitPresets.starters[0], days: Weekdays.everyDay, reminder: ClockTime(hour: 9, minute: 0), ageDays: 120, consistency: 0.9, inGroup: true),
        Sample(preset: HabitPresets.starters[2], days: Weekdays.everyDay, reminder: ClockTime(hour: 21, minute: 0), ageDays: 95, consistency: 0.8, inGroup: true),
        Sample(preset: HabitPresets.starters[4], days: Weekdays.everyDay, reminder: ClockTime(hour: 7, minute: 30), ageDays: 70, consistency: 0.75),
        Sample(preset: HabitPresets.sports[1], days: [1, 3, 5], reminder: nil, ageDays: 60, consistency: 0.7, inGroup: true),
        Sample(preset: HabitPresets.health[2], days: Weekdays.everyDay, reminder: nil, ageDays: 40, consistency: 0.95),
        Sample(preset: HabitPresets.life[1], days: Weekdays.weekends, reminder: nil, ageDays: 30, consistency: 0.9, hidden: true),
    ]

    private static let moods: [Mood] = [.good, .great, .calm, .good, .tired, .good, .great, .calm, .sad, .good]

    /// Replaces all data with the samples.
    static func load(in context: ModelContext) {
        HabitActions.deleteAll(in: context)
        let today = Day.today

        for (index, sample) in samples.enumerated() {
            let preset = sample.preset
            let habit = Habit(
                name: preset.name, icon: preset.icon, color: preset.color, kind: preset.kind,
                goal: preset.goal, unit: preset.unit, days: sample.days, time: preset.time,
                reminder: sample.reminder, sortOrder: index,
                createdAt: (today - sample.ageDays).start
            )
            habit.isHidden = sample.hidden
            habit.inGroup = sample.inGroup
            context.insert(habit)

            for offset in stride(from: sample.ageDays, through: 1, by: -1) {
                let day = today - offset
                guard sample.days.contains(day.weekday) else { continue }
                let roll = noise(Double(index * 1000 + offset))
                // Recent days are kept clean so the current streaks read well.
                let met = offset <= 5 || roll < sample.consistency
                let value = met ? goalValue(habit) : partialValue(habit, roll: roll)
                guard value > 0 || habit.kind == .quit else { continue }
                let entry = Completion(day: day.key, value: value, goal: habit.goal)
                if offset == 3, index == 1 { entry.memo = "Finished the chapter before bed." }
                habit.completions.append(entry)
            }
            // The book is one day away from a finished print.
            while index == 1, Int(InkMath.total(habit.record(today: today), through: today)) % PrintSheet.length != PrintSheet.length - 1,
                  let oldest = habit.completions.min(by: { $0.day < $1.day }) {
                habit.completions.removeAll { $0 === oldest }
                context.delete(oldest)
            }
            // A day in progress: one habit done, one part-way.
            if sample.days.contains(today.weekday) {
                if index == 0 { habit.completions.append(Completion(day: today.key, value: max(1, habit.goal / 2))) }
                if index == 4 { habit.completions.append(Completion(day: today.key, value: habit.goal)) }
            }
        }

        for offset in 0..<28 where noise(Double(offset) * 7.3) < 0.8 {
            // Evening check-ins, except that today's never sits later than now.
            let evening = (today - offset).start.addingTimeInterval(20 * 3600)
            let date = min(evening, .now)
            let mood = moods[offset % moods.count]
            let feelings = [MoodConfig.feelings[offset % 6]]
            let impacts = [MoodConfig.impacts[offset % MoodConfig.impacts.count]]
            context.insert(MoodEntry(mood: mood, feelings: feelings, impacts: impacts, date: date))
        }
        HabitActions.save(context)
    }

    private static func goalValue(_ habit: Habit) -> Int {
        habit.kind == .build ? habit.goal : 0
    }

    private static func partialValue(_ habit: Habit, roll: Double) -> Int {
        habit.kind == .build ? Int(Double(habit.goal) * roll * 0.6) : habit.goal + 1
    }

    /// Deterministic pseudo-random in 0..<1, so the sample looks the same on every load.
    private static func noise(_ seed: Double) -> Double {
        let x = sin(seed * 12.9898) * 43758.5453
        return x - x.rounded(.down)
    }
}
