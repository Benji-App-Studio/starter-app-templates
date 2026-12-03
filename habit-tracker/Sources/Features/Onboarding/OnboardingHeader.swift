import SwiftUI

/// Back on the left, the five-part quiz bar in the middle, Skip on the right while in the quiz.
struct OnboardingHeader: View {
    let canGoBack: Bool
    let quizProgress: Int?
    let back: () -> Void
    let skip: (() -> Void)?

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            if canGoBack {
                Button(action: back) {
                    Image(systemName: "chevron.left")
                        .font(Theme.Typeface.bodyStrong)
                        .foregroundStyle(Theme.ink)
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Back")
            } else {
                // Keeps the bar centred when there is nothing to go back to.
                Color.clear.frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
            }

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

            if let skip {
                Button(action: skip) {
                    Text("Skip")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.secondary)
                        .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
            } else {
                Color.clear.frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
            }
        }
        .padding(.horizontal, Theme.Spacing.xs)
    }
}
