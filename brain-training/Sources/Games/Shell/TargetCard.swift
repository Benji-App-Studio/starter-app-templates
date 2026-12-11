import SwiftUI

/// "Your target score": what beats your best, and Start.
struct TargetCard: View {
    let target: Int
    let onStart: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Mascot(pose: .thumbsUp, size: Theme.Size.stepArt)
            Text("Your target score")
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.muted)
            Text(target, format: .number)
                .font(Theme.Typeface.score)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
            Text("Reach it to climb a stage.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
            PrimaryButton(title: "Start", action: onStart)
                .accessibilityIdentifier("game-start")
        }
        .multilineTextAlignment(.center)
    }
}
