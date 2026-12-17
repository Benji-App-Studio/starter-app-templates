import SwiftUI

/// "Your target score": what beats your best, and Start.
struct TargetCard: View {
    let target: Int
    let onStart: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Mascot(pose: .thumbsUp, size: Theme.Size.stepArt)
            VStack(spacing: Theme.Spacing.xs) {
                Text("Your target score")
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.muted)
                HStack(spacing: Theme.Spacing.sm) {
                    Image(decorative: "trophy")
                        .resizable()
                        .scaledToFit()
                        .frame(width: Theme.Size.iconWell + Theme.Spacing.xs, height: Theme.Size.iconWell + Theme.Spacing.xs)
                    Text(target, format: .number)
                        .font(Theme.Typeface.score)
                        .monospacedDigit()
                        .foregroundStyle(Theme.gold)
                }
                Text("Reach it to climb a stage.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
            }
            .frame(maxWidth: .infinity)
            .card(padding: Theme.Spacing.lg)
            PrimaryButton(title: "Start", action: onStart)
                .accessibilityIdentifier("game-start")
        }
        .multilineTextAlignment(.center)
    }
}
