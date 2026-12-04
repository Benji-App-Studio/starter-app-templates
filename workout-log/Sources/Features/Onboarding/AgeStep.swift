import SwiftUI

/// "How old are you?": a number wheel with the accent pill, and why we ask.
struct AgeStep: View {
    @Bindable var flow: OnboardingFlow

    var body: some View {
        QuestionPage(bubble: OnboardingConfig.ageBubble) {
            VStack(spacing: Theme.Spacing.md) {
                WheelPicker(values: Array(OnboardingConfig.ageRange), selection: $flow.age)
                    .padding(.horizontal, Theme.Size.heroInset)
                    .accessibilityLabel(OnboardingConfig.ageBubble)
                Label(OnboardingConfig.ageInfo, systemImage: "info.circle")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, Theme.Spacing.xl)
        }
    }
}
