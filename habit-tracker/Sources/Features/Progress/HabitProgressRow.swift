import SwiftUI

/// One habit on Progress: its symbol, name, streak and the last seven days. Tap to open it.
struct HabitProgressRow: View {
    let habit: Habit
    let stats: HabitStats
    let today: Date
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let isLarge = dynamicTypeSize.isAccessibilitySize
        Button(action: action) {
            HStack(alignment: isLarge ? .top : .center, spacing: Theme.Spacing.sm) {
                IconSocket(symbol: habit.symbol)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(habit.name)
                        .font(Theme.Typeface.label)
                        .lineLimit(isLarge ? 3 : 1)
                    Text(streakText)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .monospacedDigit()
                        .lineLimit(isLarge ? 3 : 1)
                    // At accessibility sizes the week moves under the text so the name keeps the width.
                    if isLarge {
                        WeekDots(record: habit.record, today: today)
                            .padding(.top, Theme.Spacing.xxs)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if !isLarge {
                    WeekDots(record: habit.record, today: today)
                }
            }
            .padding(Theme.Spacing.md)
        }
        .buttonStyle(KeyButtonStyle())
        .accessibilityLabel("\(habit.name), \(streakText)")
        .accessibilityValue(weekText)
        .accessibilityHint("Opens the habit")
    }

    /// What the seven dots show, for VoiceOver.
    private var weekText: String {
        let days = (0..<7).map { DayMath.addDays(today, $0 - 6) }
        let due = days.count { StreakMath.isScheduled(habit.record, on: $0) }
        let done = days.count { StreakMath.isDone(habit.record, on: $0) }
        return due == 0 ? "Nothing due in the last 7 days" : "Done \(done) of \(due) due days in the last 7 days"
    }

    private var streakText: String {
        let current = stats.currentStreak > 0 ? "\(stats.currentStreak)-day streak" : "No streak yet"
        return "\(current), best \(stats.bestStreak)"
    }
}
