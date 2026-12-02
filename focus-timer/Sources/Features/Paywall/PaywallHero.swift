import SwiftUI

/// The dial set to your length, and a full day of goal dots under it: what a good day looks like.
struct PaywallHero: View {
    let minutes: Int
    let goal: Int

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            DialView(minutes: Double(minutes), spokenLabel: "Your dial", spokenValue: TimeFormat.spokenMinutes(minutes)) {
                DialReading(number: "\(minutes)", caption: "minutes")
            }
            .frame(width: Theme.Size.paywallDial, height: Theme.Size.paywallDial)
            GoalDots(goal: goal, done: goal, size: Theme.Size.goalDotLarge)
            Text("\(goal) sessions a day, about \(TimeFormat.minutes(minutes * goal)) of focus")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity)
    }
}
