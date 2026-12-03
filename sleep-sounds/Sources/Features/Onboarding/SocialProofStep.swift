import SwiftUI

/// "Made for slow, quiet nights": the kicker, a title and three quotes, one under another.
struct SocialProofStep: View {
    let step: OnboardingStep
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
            StepHeader(step: step)
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(Array(OnboardingConfig.quotes.enumerated()), id: \.offset) { index, quote in
                    QuoteCard(quote: quote)
                        .opacity(shown ? 1 : 0)
                        .offset(y: shown || reduceMotion ? 0 : 12)
                        .animation(Motion.step.delay(Double(index) * 0.12), value: shown)
                }
            }
        }
        .onAppear { shown = true }
    }
}
