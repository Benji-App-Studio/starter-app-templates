import SwiftUI

/// A group of rows or facts: one rounded card with the page's margin around it.
struct Card<Content: View>: View {
    var padding: CGFloat = Theme.Spacing.lg
    var spacing: CGFloat = Theme.Spacing.md
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: spacing) { content }
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card))
    }
}

/// A card of rows. The rows bring their own height, so it has less room above and under them.
struct RowCard<Content: View>: View {
    var title: String?
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let title { CardTitle(title).padding(.top, Theme.Spacing.sm).padding(.bottom, Theme.Spacing.xxs) }
            content
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.xxs)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card))
    }
}

/// The thin line between two rows, inside the card.
struct RowLine: View {
    var inset: CGFloat = 0
    var body: some View {
        Rectangle().fill(Theme.line).frame(height: 1).padding(.leading, inset).accessibilityHidden(true)
    }
}
