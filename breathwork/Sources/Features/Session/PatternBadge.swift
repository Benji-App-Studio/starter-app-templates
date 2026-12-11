import SwiftUI

/// The pattern of the exercise playing, e.g. "in 4 · hold 7 · out 8".
struct PatternBadge: View {
    let exercise: Exercise

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Image(systemName: "lungs")
                .accessibilityHidden(true)
            Text(exercise.patternText)
                .monospacedDigit()
        }
        .font(Theme.Typeface.label)
        .foregroundStyle(Theme.Dusk.ink)
        .padding(.horizontal, Theme.Spacing.sm)
        .padding(.vertical, Theme.Spacing.xs)
        .background(Theme.Dusk.card, in: .capsule)
        .accessibilityLabel("Pattern: \(exercise.patternText)")
    }
}
