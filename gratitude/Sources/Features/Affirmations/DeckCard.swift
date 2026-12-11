import SwiftUI

/// A bundled deck: its cover art on a pastel card, the title, and a padlock when it is Premium.
struct DeckCard: View {
    let deck: AffirmationDeck
    let isLocked: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            ArtImage(deck.art)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            Text(deck.title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(Theme.Spacing.sm)
        .frame(width: Theme.Size.deckCard.width, height: Theme.Size.deckCard.height + 24)
        .background(Theme.Pastel.at(deck.tint), in: .rect(cornerRadius: Theme.Radius.card))
        .overlay(alignment: .topTrailing) {
            if isLocked {
                LockBadge().padding(Theme.Spacing.xs)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(deck.title), \(deck.lines.count) affirmations\(isLocked ? ", Premium" : "")")
    }
}
