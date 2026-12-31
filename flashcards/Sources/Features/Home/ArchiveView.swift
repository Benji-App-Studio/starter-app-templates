import SwiftData
import SwiftUI

/// Decks that rest. Each can go back to its shelf or be deleted.
struct ArchiveView: View {
    @Environment(\.tabBarRoom) private var tabBarRoom
    @Query(filter: #Predicate<Deck> { $0.isArchived }, sort: \Deck.name) private var decks: [Deck]
    @State private var pendingDelete: Deck?
    @State private var pendingArchive: Deck?
    @State private var toast: ToastMessage?

    var body: some View {
        ScrollView {
            LazyVStack(spacing: Theme.Spacing.sm) {
                if decks.isEmpty {
                    EmptyStateView(art: "art-archive", title: "Nothing in the archive",
                                   message: "Put a deck here to rest. Its cards and progress stay, but it leaves Home and today's count.")
                        .padding(.top, Theme.Spacing.section)
                }
                ForEach(decks) { deck in
                    ArchiveRow(deck: deck) { restore(deck) } onDelete: { pendingDelete = deck }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, tabBarRoom)
        }
        .background(Theme.background)
        .navigationTitle("Archive")
        .navigationBarTitleDisplayMode(.inline)
        .deckConfirmations(archive: $pendingArchive, delete: $pendingDelete)
        .toast($toast, room: tabBarRoom)
        .haptic(.success, trigger: decks.count) { old, new in new < old }
    }

    private func restore(_ deck: Deck) {
        withAnimation(Motion.step) { deck.isArchived = false }
        toast = ToastMessage(text: "\(deck.name) is back on Home")
    }
}
