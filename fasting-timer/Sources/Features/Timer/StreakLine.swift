import SwiftUI

/// "6-day streak" above the ring, in gold because each of those days reached its goal.
/// The line keeps its height when there is no streak, so the ring never resizes.
struct StreakLine: View {
    let fasts: [Fast]

    var body: some View {
        TimelineView(.everyMinute) { timeline in
            let streak = Streaks(fasts: fasts, now: timeline.date).current
            Label("\(streak)-day streak", systemImage: "flame.fill")
                .font(Theme.Typeface.label)
                .monospacedDigit()
                .foregroundStyle(Theme.gold)
                .opacity(streak > 0 ? 1 : 0)
                .accessibilityHidden(streak == 0)
        }
        .frame(height: Theme.Size.streakLine)
    }
}
