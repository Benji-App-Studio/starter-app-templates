import SwiftUI

/// A key on the board for one habit due today. Hold to check it off, tap to open it. Along the
/// bottom, this week as pegs.
struct HabitTile: View {
    let habit: Habit
    let record: HabitRecord
    let today: Date
    let streak: Int
    /// The reminder time is only shown while reminders are actually on.
    let remindersEnabled: Bool
    let onToggle: () -> Void
    let onOpen: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let isDone = record.done.contains(DayMath.dayKey(today))
        HoldToComplete(
            isDone: isDone,
            accessibilityLabel: accessibilityLabel(isDone: isDone),
            onToggle: onToggle,
            onOpen: onOpen
        ) { hold in
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                HStack(alignment: .top) {
                    HoldRing(fill: hold.fill, isDone: isDone) {
                        Image(systemName: habit.symbol)
                            .font(.title3)
                            .foregroundStyle(isDone ? Theme.onAccent : Theme.accent)
                    }
                    Spacer(minLength: Theme.Spacing.xs)
                    Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                        .font(.title3)
                        .foregroundStyle(isDone ? Theme.onAccent : Theme.track)
                        .contentTransition(.symbolEffect(.replace))
                }
                Text(habit.name)
                    .font(Theme.Typeface.label)
                    // Two reserved lines keep a row of keys even; one key a row at large sizes can grow.
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? 5 : 2, reservesSpace: !dynamicTypeSize.isAccessibilitySize)
                    .frame(maxWidth: .infinity, alignment: .leading)
                StreakLine(streak: streak, isDone: isDone, schedule: schedule, scheduleSymbol: scheduleSymbol)
                WeekPegs(record: record, today: today, onAccent: isDone)
            }
            .foregroundStyle(isDone ? Theme.onAccent : Theme.ink)
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.keyMinHeight, maxHeight: .infinity, alignment: .topLeading)
            .key(fill: isDone ? Theme.accent : Theme.surface, isPressed: hold.isPressing)
            .animation(Motion.step, value: isDone)
        }
    }

    private var schedule: String {
        guard remindersEnabled, let reminder = habit.reminder else { return Weekdays.describe(record.days) }
        return reminder.formatted
    }

    private var scheduleSymbol: String {
        remindersEnabled && habit.reminder != nil ? "bell" : "calendar"
    }

    private func accessibilityLabel(isDone: Bool) -> String {
        var parts = [habit.name]
        if isDone { parts.append("done today") }
        if streak > 0 { parts.append("\(streak) day streak") }
        if let week = WeekPegs.summary(record, today: today) { parts.append(week) }
        return parts.joined(separator: ", ")
    }
}
