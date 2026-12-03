import SwiftUI

/// Back on the left, the five-part quiz bar in the middle, Skip on the right while in the quiz.
struct OnboardingHeader: View {
    let canGoBack: Bool
    let quizProgress: Int?
    let back: () -> Void
    let skip: (() -> Void)?

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: back) {
                Image(systemName: "chevron.left")
                    .font(Theme.Typeface.bodyStrong)
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .opacity(canGoBack ? 1 : 0)
            .disabled(!canGoBack)
            .accessibilityLabel("Back")
            .accessibilityHidden(!canGoBack)

            if let quizProgress {
                HStack(spacing: Theme.Spacing.xxs) {
                    ForEach(1...5, id: \.self) { part in
                        Capsule()
                            .fill(part <= quizProgress ? Theme.accent : Theme.track)
                            .frame(height: Theme.Size.onboardingBar)
                    }
                }
                .animation(Motion.fill, value: quizProgress)
                .accessibilityElement()
                .accessibilityLabel("Question \(quizProgress) of 5")
            } else {
                Spacer()
            }

            Button("Skip") { skip?() }
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.secondary)
                .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                .buttonStyle(PressStyle())
                .opacity(skip == nil ? 0 : 1)
                .disabled(skip == nil)
                .accessibilityHidden(skip == nil)
        }
        .padding(.horizontal, Theme.Spacing.xs)
    }
}
