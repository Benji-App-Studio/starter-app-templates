import SwiftUI

/// The bar across the top of the quiz with "n/15" beside it.
struct OnboardingProgress: View {
    let step: OnboardingStep

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            GeometryReader { proxy in
                Capsule()
                    .fill(Theme.track)
                    .overlay(alignment: .leading) {
                        Capsule()
                            .fill(Theme.accent)
                            .frame(width: proxy.size.width * CGFloat(step.number) / CGFloat(OnboardingStep.count))
                    }
            }
            .frame(height: Theme.Size.progressBar)
            .motion(Motion.value, value: step)
            Text("\(step.number)/\(OnboardingStep.count)")
                .font(Theme.Typeface.small.weight(.semibold).monospacedDigit())
                .foregroundStyle(Theme.muted)
                .contentTransition(.numericText())
                .motion(Motion.tick, value: step)
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Step \(step.number) of \(OnboardingStep.count)")
    }
}
