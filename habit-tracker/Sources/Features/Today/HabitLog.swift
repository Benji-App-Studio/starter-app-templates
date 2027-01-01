import SwiftData
import SwiftUI

/// Logging from any screen: writes the day, then sees what it led to. A sheet can be finished, the
/// whole day can be done, and the habit can ask for a memo.
enum HabitLog {
    /// Goals up to this size are counted one by one; for larger ones a tap means "all of it".
    private static let countedGoal = 12

    static func isCounted(_ habit: Habit) -> Bool {
        habit.kind == .build && (2...countedGoal).contains(habit.goal)
    }

    /// One more, or on a day that is done one less.
    static func count(_ habit: Habit, on day: Day, model: AppModel, in context: ModelContext) {
        set(habit.value(on: day) + (habit.isMet(on: day) ? -1 : 1), for: habit, on: day, model: model, in: context)
    }

    /// The whole day, or nothing of it.
    static func toggle(_ habit: Habit, on day: Day, model: AppModel, in context: ModelContext) {
        let wasMet = habit.isMet(on: day)
        change(habit, on: day, model: model, in: context) { HabitActions.toggleDone(habit, on: day, in: context) }
        if wasMet { AccessibilityNotification.Announcement("Taken back").post() }
    }

    static func set(_ value: Int, for habit: Habit, on day: Day, model: AppModel, in context: ModelContext) {
        change(habit, on: day, model: model, in: context) {
            HabitActions.setValue(value, for: habit, on: day, in: context)
        }
    }

    private static func change(_ habit: Habit, on day: Day, model: AppModel, in context: ModelContext, write: () -> Void) {
        let today = model.today
        let wasMet = habit.isMet(on: day)
        let before = InkMath.total(habit.record(today: today), through: today)
        // Before the day is written, or the next sheet would show for a moment.
        model.hold(habit.id, finished: InkMath.finished(before))
        write()
        let after = InkMath.total(habit.record(today: today), through: today)
        let number = InkMath.finished(after)
        if number <= InkMath.finished(before) { model.letGo() }
        guard after > before else { return }

        model.tipDone = true
        if number > InkMath.finished(before) {
            model.finished = FinishedSheet(habitID: habit.id, habitName: habit.name, sheet: habit.sheet(number - 1), number: number, day: day)
        }
        guard !wasMet, habit.isMet(on: day) else { return }
        if habit.showsMemo, habit.completion(on: day)?.memo.isEmpty != false {
            model.memoAsk = MemoAsk(habit: habit, day: day)
        }
        let all = ((try? context.fetch(FetchDescriptor<Habit>())) ?? []).filter { !$0.isArchived && !$0.isHidden }
        if day == today, StreakMath.summary(all.map { $0.record(today: today) }, on: today).share == 1 {
            model.cheers += 1
            AccessibilityNotification.Announcement("All done today").post()
        } else {
            AccessibilityNotification.Announcement("Done").post()
        }
    }
}
