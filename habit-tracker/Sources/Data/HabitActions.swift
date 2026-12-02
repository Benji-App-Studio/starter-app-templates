import Foundation
import SwiftData

/// The writes screens make, kept in one place so reminders always follow the data.
enum HabitActions {
    /// Marks the habit done on that day, or undoes it when it already is.
    static func toggle(_ habit: Habit, on date: Date = .now, in context: ModelContext) {
        let key = DayMath.dayKey(date)
        if let existing = habit.completions.first(where: { $0.day == key }) {
            habit.completions.removeAll { $0 === existing }
            context.delete(existing)
        } else {
            let completion = Completion(day: key)
            context.insert(completion)
            habit.completions.append(completion)
        }
        try? context.save()
    }

    /// Adds a starter habit due every day at the check-in time.
    @discardableResult
    static func add(_ starter: Starter, reminder: ClockTime, remindersEnabled: Bool, in context: ModelContext) -> Habit {
        let habit = Habit(name: starter.name, symbol: starter.symbol, days: Weekdays.everyDay, reminder: reminder)
        context.insert(habit)
        try? context.save()
        let plan = habit.reminderPlan
        Task { await ReminderScheduler.sync(plan, enabled: remindersEnabled) }
        return habit
    }

    /// Removes the habit, its check-ins and its reminders.
    static func delete(_ habit: Habit, in context: ModelContext) {
        let id = habit.id
        context.delete(habit)
        try? context.save()
        ReminderScheduler.cancel(habitID: id)
    }

    /// Removes every habit, check-in and reminder.
    static func deleteAll(in context: ModelContext) {
        ReminderScheduler.cancelAll()
        // One by one rather than a batch delete, so @Query screens update and check-ins cascade.
        let habits = (try? context.fetch(FetchDescriptor<Habit>())) ?? []
        habits.forEach(context.delete)
        try? context.save()
    }
}
