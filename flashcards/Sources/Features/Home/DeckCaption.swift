import SwiftUI

/// Under a box: what is waiting in it. At large text sizes it repeats the name, which is printed small
/// on the box.
struct DeckCaption: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let deck: Deck

    var body: some View {
        let today = deck.cardsForToday().count
        VStack(alignment: .leading, spacing: 0) {
            if typeSize.isAccessibilitySize {
                Text(deck.name).foregroundStyle(Theme.ink)
            }
            Text(text(today))
                .foregroundStyle(today > 0 ? Theme.ink : Theme.secondary)
                .contentTransition(.numericText())
        }
        .font(Theme.Typeface.caption.weight(.semibold))
        // As wide as its box: larger words would break in two.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityHidden(true)
    }

    private func text(_ today: Int) -> String {
        if deck.cards.isEmpty { return "Empty box" }
        return today == 0 ? "All done today" : today == 1 ? "1 card ready" : "\(today) cards ready"
    }
}
