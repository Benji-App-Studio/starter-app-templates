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

/// The thin line between two rows, inside the card.
struct RowLine: View {
    var inset: CGFloat = 0
    var body: some View {
        Rectangle().fill(Theme.line).frame(height: 1).padding(.leading, inset).accessibilityHidden(true)
    }
}

/// A mask for a list on water: it runs out softly at the top and the bottom.
struct SoftEdges: View {
    private let edge: CGFloat = 12

    var body: some View {
        VStack(spacing: 0) {
            LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom).frame(height: edge)
            Color.black
            LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom).frame(height: edge)
        }
    }
}
