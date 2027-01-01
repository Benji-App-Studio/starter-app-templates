import Foundation
import SwiftData

/// The writes screens make, kept in one place so reminders always follow the data.
enum HabitActions {
    /// The day's log, created on first use.
    private static func entry(_ habit: Habit, on day: Day, in context: ModelContext) -> Completion {
        if let existing = habit.completion(on: day) { return existing }
        let entry = Completion(day: day.key)
        context.insert(entry)
        habit.completions.append(entry)
        return entry
    }

    /// Sets the day's value, clearing a skip.
    static func setValue(_ value: Int, for habit: Habit, on day: Day, in context: ModelContext) {
        let entry = entry(habit, on: day, in: context)
        entry.value = max(0, value)
        entry.goal = habit.goal
        entry.skipped = false
        save(context)
    }

    /// Straight to the goal, or back when it is already met. A quit day that is taken back goes one over
    /// the allowance: that is what "I slipped" means.
    static func toggleDone(_ habit: Habit, on day: Day, in context: ModelContext) {
        let met = habit.isMet(on: day)
        switch habit.kind {
        case .build: setValue(met ? 0 : habit.goal, for: habit, on: day, in: context)
        case .quit: setValue(met ? habit.goal + 1 : 0, for: habit, on: day, in: context)
        }
    }

    /// Skips the day (or un-skips it): not due, so the streak neither grows nor breaks.
    static func toggleSkip(_ habit: Habit, on day: Day, in context: ModelContext) {
        let entry = entry(habit, on: day, in: context)
        entry.skipped.toggle()
        if entry.skipped { entry.value = 0 }
        if !entry.skipped, entry.memo.isEmpty { remove(entry, of: habit, in: context) }
        save(context)
    }

    static func setMemo(_ memo: String, for habit: Habit, on day: Day, in context: ModelContext) {
        if memo.isEmpty, habit.completion(on: day) == nil { return }
        entry(habit, on: day, in: context).memo = memo
        save(context)
    }

    private static func remove(_ entry: Completion, of habit: Habit, in context: ModelContext) {
        habit.completions.removeAll { $0 === entry }
        context.delete(entry)
    }

    /// Inserts a new habit at the end of the list.
    static func insert(_ habit: Habit, in context: ModelContext) {
        let last = ((try? context.fetch(FetchDescriptor<Habit>())) ?? []).map(\.sortOrder).max() ?? -1
        habit.sortOrder = last + 1
        context.insert(habit)
        save(context)
    }

    /// Takes a habit off the press, or puts it back. The time between does not count as missed.
    static func setArchived(_ archived: Bool, for habit: Habit, today: Day, in context: ModelContext) {
        guard archived != habit.isArchived else { return }
        var schedule = habit.schedule
        let days = schedule.days
        if archived {
            schedule.change(to: [], today: today + 1)
        } else if schedule.past.isEmpty {
            // Archived by an older version that wrote no day down: count again from today.
            schedule.past = [HabitSchedule.Past(until: today, days: [])]
        } else {
            schedule.days = []
            schedule.change(to: days, today: today)
        }
        habit.pastDays = schedule.text
        habit.isArchived = archived
        save(context)
    }

    static func setHidden(_ hidden: Bool, for habit: Habit, in context: ModelContext) {
        habit.isHidden = hidden
        save(context)
    }

    /// Writes the new order after a drag in the habit manager.
    static func reorder(_ habits: [Habit], in context: ModelContext) {
        for (index, habit) in habits.enumerated() { habit.sortOrder = index }
        save(context)
    }

    /// Removes the habit, its logs, its prints and its reminders.
    static func delete(_ habit: Habit, in context: ModelContext) {
        context.delete(habit)
        save(context)
    }

    static func saveMood(_ mood: Mood, feelings: [String], impacts: [String], note: String, in context: ModelContext) {
        context.insert(MoodEntry(mood: mood, feelings: feelings, impacts: impacts, note: note))
        save(context)
    }

    static func delete(_ mood: MoodEntry, in context: ModelContext) {
        context.delete(mood)
        save(context)
    }

    /// Removes every habit, log, mood and reminder.
    static func deleteAll(in context: ModelContext) {
        // One by one rather than a batch delete, so @Query screens update and logs cascade.
        ((try? context.fetch(FetchDescriptor<Habit>())) ?? []).forEach(context.delete)
        ((try? context.fetch(FetchDescriptor<MoodEntry>())) ?? []).forEach(context.delete)
        save(context)
    }

    /// Older versions wrote the days of a Buddhist or Japanese calendar into the logs. Writes them again
    /// as Gregorian days; does nothing on a phone with the usual calendar.
    static func repairDays(in context: ModelContext) {
        let calendar = Calendar.current
        guard calendar.identifier != .gregorian else { return }
        let usual = 2000...2200
        for entry in (try? context.fetch(FetchDescriptor<Completion>())) ?? [] {
            let parts = entry.day.split(separator: "-").compactMap { Int($0) }
            guard parts.count == 3, !usual.contains(parts[0]),
                  let date = calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2])) else { continue }
            entry.day = Day(date).key
        }
        save(context)
    }

    static func save(_ context: ModelContext) {
        try? context.save()
        ReminderScheduler.refresh(from: context)
    }
}
