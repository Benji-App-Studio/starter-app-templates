import SwiftUI

/// One habit on Progress: its symbol, name, streak, and its last 30 days as a bar with the share
/// printed at the end. Tap to open it.
struct HabitProgressRow: View {
    let habit: Habit
    let stats: HabitStats
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let isLarge = dynamicTypeSize.isAccessibilitySize
        Button(action: action) {
            HStack(alignment: isLarge ? .top : .center, spacing: Theme.Spacing.sm) {
                IconSocket(symbol: habit.symbol)
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                        Text(habit.name)
                            .font(Theme.Typeface.label)
                            .lineLimit(isLarge ? 3 : 1)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(rateText)
                            .font(Theme.Typeface.captionStrong)
                            .monospacedDigit()
                            .lineLimit(1)
                    }
                    RateBar(rate: stats.rate30)
                    Text(streakText)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .monospacedDigit()
                        .lineLimit(isLarge ? 3 : 1)
                }
            }
            .padding(Theme.Spacing.md)
        }
        .buttonStyle(KeyButtonStyle())
        .accessibilityLabel("\(habit.name), \(streakText)")
        .accessibilityValue("\(rateText) of due days in the last 30 days")
        .accessibilityHint("Opens the habit")
    }

    private var rateText: String {
        stats.rate30.formatted(.percent.precision(.fractionLength(0)))
    }

    private var streakText: String {
        let current = stats.currentStreak > 0 ? "\(stats.currentStreak)-day streak" : "No streak yet"
        return "\(current), best \(stats.bestStreak)"
    }
}
