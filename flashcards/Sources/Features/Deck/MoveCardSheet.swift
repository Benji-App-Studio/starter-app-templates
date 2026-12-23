import SwiftData
import SwiftUI

struct MoveCardSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<Deck> { !$0.isArchived }, sort: \Deck.sortIndex) private var decks: [Deck]
    let card: Card
    let from: Deck

    var body: some View {
        NavigationStack {
            List {
                ForEach(decks.filter { $0 != from }) { deck in
                    Button {
                        from.cards.removeAll { $0 == card }
                        deck.cards.append(card)
                        dismiss()
                    } label: {
                        HStack(spacing: Theme.Spacing.sm) {
                            DeckIcon(deck: deck, size: 36)
                            Text(deck.name).foregroundStyle(Theme.ink)
                        }
                        .frame(minHeight: Theme.Size.tap)
                    }
                }
            }
            .overlay {
                if decks.count < 2 {
                    ContentUnavailableView("No other decks", systemImage: "rectangle.stack",
                                           description: Text("Create another deck first."))
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Move card to")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
