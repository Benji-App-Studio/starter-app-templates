import SwiftUI

/// The bottom line of a habit key: the streak with a flame, or where it stands.
struct StreakLine: View {
    let streak: Int
    let isDone: Bool

    var body: some View {
        if streak > 0 {
            Label {
                Text(streak == 1 ? "1 day" : "\(streak) days")
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(streak)))
            } icon: {
                Image(systemName: "flame.fill")
                    .foregroundStyle(isDone ? Theme.onAccent : Theme.streak)
            }
            .labelStyle(ChipLabelStyle())
            .font(Theme.Typeface.caption)
            .foregroundStyle(isDone ? Theme.onAccent : Theme.secondary)
        } else {
            Text(isDone ? "Done today" : "No streak yet")
                .font(Theme.Typeface.caption)
                .foregroundStyle(isDone ? Theme.onAccent : Theme.secondary)
        }
    }
}
