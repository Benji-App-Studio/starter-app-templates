import SwiftUI

/// Step 10: the Breath Score from the test, with confetti and a way to try again.
struct ScoreStep: View {
    let seconds: Double
    let onRetry: () -> Void

    var body: some View {
        let score = BreathScore.score(seconds: seconds)
        VStack(spacing: Theme.Spacing.xl) {
            StepText(lead: "Your breath out lasted \(Formats.seconds(seconds)) seconds", emphasis: "Your Breath Score")
            ScoreRing(score: score)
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
