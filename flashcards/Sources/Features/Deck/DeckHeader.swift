import SwiftUI

/// The top of a deck's page: its box on a table of its own color, today's count and the study button.
struct DeckHeader: View {
    let deck: Deck
    let onStudy: () -> Void
    let onPractice: () -> Void
    let onAdd: () -> Void

    var body: some View {
        let today = deck.cardsForToday().count
        VStack(spacing: Theme.Spacing.md) {
            DeckBox(cover: deck.cover, title: deck.name, width: 156, standing: min(3, today))
            VStack(spacing: Theme.Spacing.xxs) {
                Text(deck.name)
                    .font(Theme.Typeface.statement)
                    .accessibilityAddTraits(.isHeader)
                Text(detail(today))
                    .font(Theme.Typeface.callout)
                    .contentTransition(.numericText())
            }
            .multilineTextAlignment(.center)
            .foregroundStyle(deck.cover.onTable)
            if deck.cards.isEmpty {
                PrimaryButton(title: "Add cards", look: .paper, action: onAdd)
            } else if today > 0 {
                PrimaryButton(title: "Study", look: .paper, action: onStudy)
            } else if !deck.activeCards.isEmpty {
                PrimaryButton(title: "Practice all cards", look: .paper, action: onPractice)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.xl)
    }

    private func detail(_ today: Int) -> String {
        if deck.cards.isEmpty { return "An empty box" }
        if today > 0 { return today == 1 ? "1 card ready to study" : "\(today) cards ready to study" }
        if deck.activeCards.isEmpty { return "All cards are frozen" }
        return "Done for today. Practice still moves each card's next review."
    }
}
