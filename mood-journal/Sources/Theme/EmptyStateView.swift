import SwiftUI

/// Mascot art over a title and a line: empty journal, empty search, no notifications.
struct EmptyStateView: View {
    let image: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Image(image)
                .resizable()
                .scaledToFit()
                .frame(height: 140)
                .accessibilityHidden(true)
            Text(title)
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
            Text(message)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.xl)
        .accessibilityElement(children: .combine)
    }
}
