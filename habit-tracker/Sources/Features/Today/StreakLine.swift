import SwiftUI

/// A line on a habit key: the streak with a flame, or before there is one, when the habit comes up
/// (its reminder time, or the days it repeats), so a fresh key still says something about itself.
struct StreakLine: View {
    let streak: Int
    let isDone: Bool
    /// Shown while there is no streak: "6:30 PM" or "Weekdays".
    let schedule: String
    let scheduleSymbol: String

    var body: some View {
        Label {
            Text(streak > 0 ? (streak == 1 ? "1 day" : "\(streak) days") : schedule)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .contentTransition(.numericText(value: Double(streak)))
        } icon: {
            Image(systemName: streak > 0 ? "flame.fill" : scheduleSymbol)
                .foregroundStyle(isDone ? Theme.onAccent : streak > 0 ? Theme.streak : Theme.muted)
                .contentTransition(.symbolEffect(.replace))
        }
        .labelStyle(ChipLabelStyle())
        .font(Theme.Typeface.caption)
        .foregroundStyle(isDone ? Theme.onAccent : Theme.secondary)
    }
}
