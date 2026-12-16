import SwiftUI

/// A page's serif title with an optional line under it.
struct OnboardingTitle: View {
    let title: String
    var message: String?
    /// The reference app sets some page bodies in ink rather than grey.
    var messageIsInk = false

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text(title)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            if let message {
                Text(message)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(messageIsInk ? Theme.ink.opacity(0.85) : Theme.secondary)
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
    }
}
