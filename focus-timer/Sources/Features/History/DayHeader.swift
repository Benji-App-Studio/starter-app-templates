import SwiftUI

/// A day in History: its name, what it added up to and how many of the goal's sessions it held,
/// and a thin bar filling toward the goal (today's in the accent). At the goal the bar turns green
/// and the text says "Goal met". The goal is counted in sessions, as everywhere in the app.
struct DayHeader: View {
    let title: String
    let minutes: Int
    let sessions: Int
    /// Sessions in the daily goal.
    let goal: Int
    let isToday: Bool

    private var isMet: Bool { goal > 0 && sessions >= goal }

    private var progress: String {
        isMet
            ? "Goal met, \(TimeFormat.minutes(minutes))"
            : "\(TimeFormat.minutes(minutes)), \(sessions) of \(goal)"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            AdaptiveStack(columnSpacing: Theme.Spacing.xxs) {
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(progress)
                    .font(Theme.Typeface.subheadline.weight(isMet ? .medium : .regular))
                    .foregroundStyle(isMet ? Theme.breakTone : Theme.secondary)
                    .monospacedDigit()
            }
            GoalBar(done: sessions, goal: goal, tint: isToday ? Theme.accent : Theme.secondary)
        }
        .padding(.top, Theme.Spacing.xl)
        .padding(.bottom, Theme.Spacing.xs)
        .listRowInsets(EdgeInsets(top: 0, leading: Theme.Spacing.gutter, bottom: 0, trailing: Theme.Spacing.gutter))
        .background(Theme.background)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}
