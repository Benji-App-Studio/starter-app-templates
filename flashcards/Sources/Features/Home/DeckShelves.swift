import SwiftUI

/// Decks as boxes, two on a board, and an empty place for the next one.
struct DeckShelves: View {
    @Environment(\.pageSize) private var page
    let decks: [Deck]
    let zoom: Namespace.ID
    let menu: DeckMenuActions
    let onNewDeck: () -> Void

    /// A place on the shelves: a deck, or the empty one at the end.
    private struct Place: Identifiable {
        let deck: Deck?
        var id: UUID { deck?.id ?? Self.empty }
        private static let empty = UUID()
    }

    private struct Row: Identifiable {
        let places: [Place]
        var id: UUID { places[0].id }
    }

    private var rows: [Row] {
        let places = decks.map { Place(deck: $0) } + [Place(deck: nil)]
        return stride(from: 0, to: places.count, by: 2).map { Row(places: Array(places[$0..<min($0 + 2, places.count)])) }
    }

    var body: some View {
        let width = (page.width - Theme.Spacing.gutter * 2 - Theme.Spacing.lg) / 2
        LazyVStack(alignment: .leading, spacing: Theme.Spacing.xl) {
            ForEach(rows) { row in
                Shelf(items: row.places, boxWidth: width, spacing: Theme.Spacing.lg) { place in
                    if let deck = place.deck { box(deck, width: width) } else { empty(width: width) }
                } caption: { place in
                    if let deck = place.deck { DeckCaption(deck: deck) }
                }
            }
        }
    }

    private func box(_ deck: Deck, width: CGFloat) -> some View {
        NavigationLink(value: HomeRoute.deck(deck)) {
            DeckBox(cover: deck.cover, title: deck.name, width: width, standing: min(3, deck.cardsForToday().count))
                .matchedTransitionSource(id: deck.id, in: zoom)
        }
        .buttonStyle(PressStyle())
        .contextMenu { DeckMenu(deck: deck, actions: menu) }
        .accessibilityLabel("\(deck.name). \(deck.subtitle)")
    }

    private func empty(width: CGFloat) -> some View {
        Button(action: onNewDeck) {
            BoxFront()
                .stroke(Theme.muted.opacity(0.7), style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
                .overlay {
                    VStack(spacing: Theme.Spacing.xs) {
                        Image(systemName: "plus").font(.system(size: 26, weight: .bold))
                        Text("New deck").font(Theme.Typeface.cover(width * 0.12))
                    }
                    .foregroundStyle(Theme.secondary)
                }
                .frame(width: width, height: DeckBox.frontHeight(width))
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("New deck")
    }
}
