import SwiftUI

/// Back and one segment per question.
struct OnboardingProgress: View {
    let current: Int
    let total: Int
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Back")
            .accessibilityIdentifier("onboarding-back")
            HStack(spacing: Theme.Spacing.xxs) {
                ForEach(0..<total, id: \.self) { index in
                    Capsule()
                        .fill(index <= current ? Theme.accent : Theme.track)
                        .frame(height: Theme.Size.progressBar / 2 + 2)
                }
            }
            .motion(Motion.value, value: current)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Question \(current + 1) of \(total)")
        }
        .padding(.horizontal, Theme.Spacing.xs)
    }
}
