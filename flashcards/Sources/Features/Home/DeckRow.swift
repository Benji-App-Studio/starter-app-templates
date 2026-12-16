import SwiftUI

struct DeckRow: View {
    let deck: Deck
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let today = deck.cardsForToday().count
        HStack(spacing: Theme.Spacing.sm) {
            DeckIcon(deck: deck)
            VStack(alignment: .leading, spacing: 2) {
                Text(deck.name)
                    .font(Theme.Typeface.callout.weight(.medium))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(typeSize.isAccessibilitySize ? nil : 2)
                Text(deck.subtitle)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(today > 0 ? Theme.accent : Theme.secondary)
                    .contentTransition(.numericText())
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, Theme.Spacing.xs)
        .accessibilityElement(children: .combine)
    }
}
