import SwiftUI

/// A titled group of rows in one rounded card.
struct CardGroup<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .padding(.leading, Theme.Spacing.xxs)
                .accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) { content }
                .foregroundStyle(Theme.ink)
                .card()
        }
    }
}
