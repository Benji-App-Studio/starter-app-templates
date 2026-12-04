import SwiftUI

/// Back on the left and, on quiz pages, the thin progress bar.
struct OnboardingTopBar: View {
    let flow: OnboardingFlow

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            HStack {
                if flow.step.allowsBack, flow.path.count > 1 {
                    Button("Back", action: flow.back)
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.accentInk)
                        .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget, alignment: .leading)
                        .buttonStyle(PressStyle())
                } else {
                    Color.clear.frame(height: Theme.Size.tapTarget)
                }
                Spacer()
            }
            if flow.step.isQuiz {
                ProgressBar(value: flow.progress, height: 4)
                    .accessibilityLabel("Questionnaire progress")
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .animation(Motion.quick, value: flow.step.isQuiz)
    }
}
