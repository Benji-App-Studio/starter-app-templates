import SwiftUI

/// Dozy tired today, rested in a week, with the moon's arrow between them.
struct BeforeAfterStep: View {
    let step: OnboardingStep

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.section) {
            StepHeader(step: step)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Theme.Spacing.xs) { cards(arrow: "arrow.right") }
                VStack(spacing: Theme.Spacing.md) { cards(arrow: "arrow.down") }
            }
        }
    }

    @ViewBuilder private func cards(arrow: String) -> some View {
        BeforeAfterCard(image: "dozy-tired", caption: "You today", tilt: -4)
        Image(systemName: arrow)
            .font(Theme.Typeface.title.weight(.bold))
            .foregroundStyle(Theme.moon)
            .accessibilityHidden(true)
        BeforeAfterCard(image: "dozy-rested", caption: "You in a week", tilt: 4)
    }
}
