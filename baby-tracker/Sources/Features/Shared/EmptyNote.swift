import SwiftUI

/// The quiet message shown where a list or chart has nothing yet, with a drawn icon.
struct EmptyNote: View {
    let icon: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            ArtIcon(name: icon, size: 60)
                .frame(width: 96, height: 96)
                .background(Theme.artBackdrop, in: .circle)
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            Text(message)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.section)
        .padding(.horizontal, Theme.Spacing.lg)
    }
}
