import Foundation
import SwiftData

/// One habit: what it is, which weekdays it is due and when to remind.
@Model
final class Habit {
    /// Stable id, also used for the habit's notification identifiers.
    var id: UUID
    var name: String
    /// SF Symbol name.
    var symbol: String
    /// Weekdays the habit is due, 0 = Sunday … 6 = Saturday, sorted.
    var days: [Int]
    /// Reminder time, or nil when this habit has no reminder.
    var reminderHour: Int?
    var reminderMinute: Int?
    /// Days before this one do not count against the streak.
    var createdAt: Date
    @Relationship(deleteRule: .cascade, inverse: \Completion.habit)
    var completions: [Completion] = []

    init(name: String, symbol: String, days: Set<Int>, reminder: ClockTime?, createdAt: Date = .now) {
        id = UUID()
        self.name = name
        self.symbol = symbol
        self.days = days.sorted()
        reminderHour = reminder?.hour
        reminderMinute = reminder?.minute
        self.createdAt = createdAt
    }

    var daySet: Set<Int> {
        get { Set(days) }
        set { days = newValue.sorted() }
    }

    var reminder: ClockTime? {
        get {
            guard let reminderHour, let reminderMinute else { return nil }
            return ClockTime(hour: reminderHour, minute: reminderMinute)
        }
        set {
            reminderHour = newValue?.hour
            reminderMinute = newValue?.minute
        }
    }

    /// A plain copy for the streak maths.
    var record: HabitRecord {
        HabitRecord(
            id: id,
            days: daySet,
            createdDay: DayMath.startOfDay(createdAt),
            done: Set(completions.map(\.day))
        )
    }

    /// What the reminder scheduler needs, safe to hand to async code.
    var reminderPlan: ReminderPlan {
        ReminderPlan(habitID: id, name: name, days: daySet, time: reminder)
    }

    func isDone(on date: Date) -> Bool {
        let key = DayMath.dayKey(date)
        return completions.contains { $0.day == key }
    }
}
