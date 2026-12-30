import SwiftUI

/// A page's serif title with an optional line under it.
struct OnboardingTitle: View {
    let title: String
    var message: String?
    /// Some page bodies are set in ink rather than grey.
    var messageIsInk = false

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text(title)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .ink(title)
                .accessibilityAddTraits(.isHeader)
            if let message {
                Text(message)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(messageIsInk ? Theme.ink.opacity(0.85) : Theme.secondary)
            }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
    }
}
