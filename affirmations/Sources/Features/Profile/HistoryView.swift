import SwiftData
import SwiftUI

/// The lines that were on screen lately, newest first, so a card that slipped by can be found.
struct HistoryView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \SeenEntry.seenAt, order: .reverse) private var entries: [SeenEntry]
    @Query(sort: \Favorite.createdAt, order: .reverse) private var favorites: [Favorite]
    @State private var confirmsClear = false
    @State private var clears = 0

    private var favoriteIDs: Set<String> { Set(favorites.map(\.affirmationID)) }

    /// One row per line: the latest time it was seen.
    private var latest: [SeenEntry] {
        var seen: Set<String> = []
        return entries.filter { seen.insert($0.affirmationID).inserted }
    }

    var body: some View {
        Group {
            if latest.isEmpty {
                ContentUnavailableView("No history yet", systemImage: "clock.arrow.circlepath", description: Text("Lines you read in the feed are listed here."))
            } else {
                List(latest) { entry in
                    LineRow(text: entry.text, caption: entry.seenAt.formatted(.relative(presentation: .named)), isFavorite: favoriteIDs.contains(entry.affirmationID)) {
                        FavoriteActions.toggle(id: entry.affirmationID, text: entry.text, favorites: favorites, in: context)
                    }
                }
                .profileList()
            }
        }
        .background(Theme.background)
        .navigationTitle("History")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Clear") { confirmsClear = true }
                    .disabled(latest.isEmpty)
            }
        }
        .confirmationDialog("Clear history?", isPresented: $confirmsClear, titleVisibility: .visible) {
            Button("Clear history", role: .destructive) {
                try? context.delete(model: SeenEntry.self)
                clears += 1
            }
        } message: {
            Text("Your favorites and collections stay.")
        }
        .sensoryFeedback(.warning, trigger: clears)
    }
}
