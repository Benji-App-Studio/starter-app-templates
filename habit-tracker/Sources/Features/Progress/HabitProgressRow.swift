import SwiftUI

/// One habit on Progress: its symbol, name, streak and the last seven days. Tap to open it.
struct HabitProgressRow: View {
    let habit: Habit
    let stats: HabitStats
    let today: Date
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                IconSocket(symbol: habit.symbol)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(habit.name)
                        .font(Theme.Typeface.label)
                        .lineLimit(1)
                    Text(streakText)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .monospacedDigit()
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                WeekDots(record: habit.record, today: today)
            }
            .padding(Theme.Spacing.md)
        }
        .buttonStyle(KeyButtonStyle())
        .accessibilityLabel("\(habit.name), \(streakText)")
        .accessibilityHint("Opens the habit")
    }

    private var streakText: String {
        let current = stats.currentStreak > 0 ? "\(stats.currentStreak)-day streak" : "No streak yet"
        return "\(current), best \(stats.bestStreak)"
    }
}
