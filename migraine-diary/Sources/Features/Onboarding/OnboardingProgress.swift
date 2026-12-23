import SwiftUI

/// The back chevron and a thin bar that fills step by step.
struct OnboardingProgress: View {
    let step: OnboardingStep
    let onBack: () -> Void

    private var fraction: CGFloat {
        CGFloat(step.rawValue) / CGFloat(OnboardingStep.allCases.count - 1)
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Back")
            Capsule()
                .fill(Theme.track)
                .frame(height: Theme.Size.progressBar)
                .overlay(alignment: .leading) {
                    GeometryReader { proxy in
                        Capsule()
                            .fill(Theme.accent)
                            .frame(width: proxy.size.width * fraction)
                    }
                }
                .motion(Motion.value, value: fraction)
                .accessibilityElement()
                .accessibilityLabel("Step \(step.rawValue + 1) of \(OnboardingStep.allCases.count)")
            Color.clear.frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
        }
        .padding(.horizontal, Theme.Spacing.xs)
    }
}
