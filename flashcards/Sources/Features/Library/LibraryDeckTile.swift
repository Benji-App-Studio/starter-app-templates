import SwiftUI

struct LibraryDeckTile: View {
    @Environment(AppModel.self) private var model
    let deck: StarterDeck
    let isAdded: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            ZStack(alignment: .topTrailing) {
                Image(deck.art)
                    .resizable()
                    .scaledToFit()
                    .padding(Theme.Spacing.md)
                    .frame(maxWidth: .infinity)
                    .frame(height: 112)
                    .background(Theme.accentSoft, in: .rect(cornerRadius: Theme.Radius.control))
                if isAdded {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title3)
                        .foregroundStyle(Theme.success)
                        .background(Circle().fill(Theme.surface))
                        .padding(Theme.Spacing.xs)
                } else if deck.isPro && !model.entitled {
                    ProBadge().padding(Theme.Spacing.xs)
                }
            }
            Text(deck.title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .lineLimit(2, reservesSpace: true)
                // Long single words ("essentials") shrink a little at the largest text sizes instead of truncating.
                .minimumScaleFactor(0.7)
                .multilineTextAlignment(.leading)
            Text("\(deck.cards.count) cards")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
        }
        .padding(Theme.Spacing.sm)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(deck.title), \(deck.cards.count) cards\(isAdded ? ", added" : "")")
    }
}
