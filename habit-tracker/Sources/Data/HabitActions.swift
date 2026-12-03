import Foundation
import SwiftData

/// The writes screens make, kept in one place so reminders always follow the data.
enum HabitActions {
    /// The day's log, created on first use.
    private static func entry(_ habit: Habit, on date: Date, in context: ModelContext) -> Completion {
        if let existing = habit.completion(on: date) { return existing }
        let entry = Completion(day: DayMath.dayKey(date))
        context.insert(entry)
        habit.completions.append(entry)
        return entry
    }

    /// Sets the day's value, clearing a skip.
    static func setValue(_ value: Int, for habit: Habit, on date: Date = .now, in context: ModelContext) {
        let entry = entry(habit, on: date, in: context)
        entry.value = max(0, value)
        entry.goal = habit.goal
        entry.skipped = false
        try? context.save()
    }

    /// One more (or one less) toward the goal.
    static func step(_ habit: Habit, by delta: Int, on date: Date = .now, in context: ModelContext) {
        setValue(habit.value(on: date) + delta, for: habit, on: date, in: context)
    }

    /// The card's check: straight to the goal, or back to zero when already met.
    static func toggleDone(_ habit: Habit, on date: Date = .now, in context: ModelContext) {
        if habit.kind == .build {
            setValue(habit.isMet(on: date) ? 0 : habit.goal, for: habit, on: date, in: context)
        } else {
            setValue(habit.isMet(on: date) && habit.completion(on: date) != nil ? habit.goal + 1 : 0, for: habit, on: date, in: context)
        }
    }

    /// Skips the day (or un-skips it): not due, so the streak neither grows nor breaks.
    static func toggleSkip(_ habit: Habit, on date: Date = .now, in context: ModelContext) {
        let entry = entry(habit, on: date, in: context)
        entry.skipped.toggle()
        if entry.skipped { entry.value = 0 }
        try? context.save()
    }

    static func setMemo(_ memo: String, for habit: Habit, on date: Date = .now, in context: ModelContext) {
        entry(habit, on: date, in: context).memo = memo
        try? context.save()
    }

    /// Inserts a new habit at the end of the list and schedules its reminder.
    static func insert(_ habit: Habit, remindersEnabled: Bool, in context: ModelContext) {
        let count = (try? context.fetchCount(FetchDescriptor<Habit>())) ?? 0
        habit.sortOrder = count
        context.insert(habit)
        try? context.save()
        resync(habit, remindersEnabled: remindersEnabled)
    }

    /// Saves edits and reschedules the habit's reminder.
    static func save(_ habit: Habit, remindersEnabled: Bool, in context: ModelContext) {
        try? context.save()
        resync(habit, remindersEnabled: remindersEnabled)
    }

    static func setArchived(_ archived: Bool, for habit: Habit, remindersEnabled: Bool, in context: ModelContext) {
        habit.isArchived = archived
        save(habit, remindersEnabled: remindersEnabled, in: context)
    }

    static func setHidden(_ hidden: Bool, for habit: Habit, in context: ModelContext) {
        habit.isHidden = hidden
        try? context.save()
    }

    /// Writes the new order after a drag in the Habit Manager.
    static func reorder(_ habits: [Habit], in context: ModelContext) {
        for (index, habit) in habits.enumerated() { habit.sortOrder = index }
        try? context.save()
    }

    /// Removes the habit, its logs and its reminders.
    static func delete(_ habit: Habit, in context: ModelContext) {
        let id = habit.id
        context.delete(habit)
        try? context.save()
        ReminderScheduler.cancel(habitID: id)
    }

    static func saveMood(_ mood: Mood, feelings: [String], impacts: [String], note: String, in context: ModelContext) {
        context.insert(MoodEntry(mood: mood, feelings: feelings, impacts: impacts, note: note))
        try? context.save()
    }

    /// Removes every habit, log, mood and reminder.
    static func deleteAll(in context: ModelContext) {
        ReminderScheduler.cancelAll()
        // One by one rather than a batch delete, so @Query screens update and logs cascade.
        ((try? context.fetch(FetchDescriptor<Habit>())) ?? []).forEach(context.delete)
        ((try? context.fetch(FetchDescriptor<MoodEntry>())) ?? []).forEach(context.delete)
        try? context.save()
    }

    private static func resync(_ habit: Habit, remindersEnabled: Bool) {
        let plan = habit.reminderPlan
        Task { await ReminderScheduler.sync(plan, enabled: remindersEnabled) }
    }
}
