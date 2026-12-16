import SwiftUI

/// Step 10: the Breath Score from the test, with confetti and a way to try again.
struct ScoreStep: View {
    let seconds: Double
    let onRetry: () -> Void

    var body: some View {
        let score = BreathScore.score(seconds: seconds)
        VStack(spacing: Theme.Spacing.xl) {
            VStack(spacing: Theme.Spacing.xxs) {
                Text("\(Formats.seconds(seconds)) seconds")
                    .font(Theme.Typeface.emphasis)
                Text("Your Breath Score is")
                    .font(Theme.Typeface.statement)
            }
            .foregroundStyle(Theme.Dusk.ink)
            .multilineTextAlignment(.center)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            ScoreRing(score: score, size: 200, lineWidth: 14)
            Text(BreathScore.note(for: score))
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.Dusk.secondary)
                .multilineTextAlignment(.center)
            Text("A practice number to track, not a health measurement.")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.Dusk.secondary)
            TextLink(title: "Try again", action: onRetry)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.Dusk.ink)
        }
    }
}
