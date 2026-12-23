import SwiftUI

/// The streak at the top of Profile: the count in a ring that fills toward the commitment,
/// and this week's dots.
struct StreakCard: View {
    let days: [PracticeDay]
    let goal: Int
    @State private var drawn = false

    private var streak: Int { Streaks.current(days) }
    private var progress: Double {
        goal > 0 ? min(Double(streak) / Double(goal), 1) : (streak > 0 ? 1 : 0)
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            ZStack {
                Circle().stroke(Theme.hairline, lineWidth: 4)
                Circle()
                    .trim(from: 0, to: drawn ? progress : 0)
                    .stroke(Theme.accent, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(Motion.value, value: progress)
                    .animation(Motion.value, value: drawn)
                Text("\(streak)")
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText(value: Double(streak)))
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                    .padding(Theme.Spacing.xs)
            }
            .frame(width: 60, height: 60)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(goal > 0 ? "\(streak) day streak, goal \(goal) days" : "\(streak) day streak")

            StreakWeekRow(week: Streaks.week(days))
        }
        .padding(Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .padding(.bottom, Theme.Spacing.sm)
        .onAppear { drawn = true }
    }
}
