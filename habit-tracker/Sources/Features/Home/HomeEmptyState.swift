import SwiftUI

/// The rocket in a pink circle, a title and a hint. On first run a bubble points down at +.
struct HomeEmptyState: View {
    let title: String
    let message: String
    let showsTip: Bool

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Spacer(minLength: Theme.Spacing.xl)
            Image("art-rocket")
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.illustrationSmall, height: Theme.Size.illustrationSmall)
                .padding(Theme.Spacing.lg)
                .background(Theme.wash, in: .circle)
                .accessibilityHidden(true)
            Text(title)
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
            Text(message)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
            Spacer(minLength: Theme.Spacing.xl)
            if showsTip {
                HomeTip()
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
