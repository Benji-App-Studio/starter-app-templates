import SwiftUI

struct OnboardingHeader: View {
    let step: OnboardingStepID
    let back: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: back) {
                Image(systemName: "chevron.left")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Back")
            .opacity(step == .done ? 0 : 1)
            .disabled(step == .done)
            .accessibilityHidden(step == .done)
            OnboardingDashes(current: step.rawValue, total: OnboardingStepID.counted)
            Color.clear.frame(width: Theme.Size.tap, height: Theme.Size.tap)
        }
        .padding(.horizontal, Theme.Spacing.xs)
    }
}
