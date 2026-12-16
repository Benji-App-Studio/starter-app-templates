import SwiftUI

/// A question centered in the open space, the answers in a white tray pinned to the bottom.
struct QuestionStepLayout<Answers: View>: View {
    let title: String
    var message: String?
    @ViewBuilder var answers: Answers

    var body: some View {
        VStack(spacing: 0) {
            // Centered while it fits; at the largest text sizes it scrolls instead of clipping.
            ViewThatFits(in: .vertical) {
                question
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                ScrollView { question }
            }
            BottomTray { answers }
        }
    }

    private var question: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text(title)
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
            if let message {
                Text(message)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, Theme.Spacing.xl)
        .padding(.vertical, Theme.Spacing.lg)
    }
}
