import SwiftData
import SwiftUI

struct ArchiveView: View {
    @Query(filter: #Predicate<Deck> { $0.isArchived }, sort: \Deck.name) private var decks: [Deck]
    @State private var pendingDelete: Deck?
    @State private var pendingArchive: Deck?

    var body: some View {
        List {
            if decks.isEmpty {
                EmptyStateView(art: "art-archive", title: "No decks in archive",
                               message: "Archived decks rest here. Their cards stay, but they leave Home and today's count.")
                    .listRowBackground(Color.clear)
            } else {
                ForEach(decks) { deck in
                    DeckRow(deck: deck)
                        .swipeActions(edge: .leading) {
                            Button("Restore", systemImage: "arrow.uturn.backward") { restore(deck) }
                                .tint(Theme.success)
                        }
                        .swipeActions(edge: .trailing) {
                            Button("Delete", systemImage: "trash") { pendingDelete = deck }.tint(Theme.danger)
                        }
                        .contextMenu {
                            Button("Restore", systemImage: "arrow.uturn.backward") { restore(deck) }
                            Button("Delete", systemImage: "trash", role: .destructive) { pendingDelete = deck }
                        }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle("Archive")
        .navigationBarTitleDisplayMode(.inline)
        .deckConfirmations(archive: $pendingArchive, delete: $pendingDelete)
        .haptic(.success, trigger: decks.count) { old, new in new < old }
    }

    private func restore(_ deck: Deck) {
        withAnimation(Motion.step) { deck.isArchived = false }
    }
}
