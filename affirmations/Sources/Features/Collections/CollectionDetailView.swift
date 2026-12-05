import SwiftData
import SwiftUI

/// The lines in one collection, with rename and delete.
struct CollectionDetailView: View {
    @Bindable var collection: AffirmationCollection
    @Environment(FeedSettings.self) private var settings
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Favorite.createdAt, order: .reverse) private var favorites: [Favorite]
    @Query private var customThemes: [CustomTheme]
    @State private var renames = false
    @State private var draftName = ""
    @State private var confirmsDelete = false
    @State private var shared: SharedCard?

    private var items: [CollectionItem] { collection.items.sorted { $0.addedAt > $1.addedAt } }
    private var favoriteIDs: Set<String> { Set(favorites.map(\.affirmationID)) }

    var body: some View {
        Group {
            if items.isEmpty {
                ContentUnavailableView("Nothing here yet", systemImage: "bookmark", description: Text("Open the share screen on a card and tap Add to collection."))
            } else {
                List {
                    ForEach(items) { item in
                        LineRow(text: item.text, isFavorite: favoriteIDs.contains(item.affirmationID)) {
                            FavoriteActions.toggle(id: item.affirmationID, text: item.text, favorites: favorites, in: context)
                        }
                        .contentShape(.rect)
                        .onTapGesture {
                            shared = SharedCard(item: FeedItem(id: item.affirmationID, text: item.text),
                                                theme: settings.themeChoice.theme(at: 0, custom: customThemes))
                        }
                        .accessibilityAddTraits(.isButton)
                    }
                    .onDelete { offsets in
                        for index in offsets { context.delete(items[index]) }
                    }
                }
                .profileList()
            }
        }
        .background(Theme.background)
        .navigationTitle(collection.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu("More", systemImage: "ellipsis.circle") {
                    Button("Rename", systemImage: "pencil") {
                        draftName = collection.name
                        renames = true
                    }
                    Button("Delete collection", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                }
            }
        }
        .alert("Rename collection", isPresented: $renames) {
            TextField("Name", text: $draftName)
            Button("Save") {
                let name = draftName.trimmingCharacters(in: .whitespacesAndNewlines)
                if !name.isEmpty { collection.name = name }
            }
            Button("Cancel", role: .cancel) {}
        }
        .confirmationDialog("Delete \"\(collection.name)\"?", isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                context.delete(collection)
                dismiss()
            }
        } message: {
            Text("The lines stay in the library and in your favorites.")
        }
        .fullScreenCover(item: $shared) { ShareView(card: $0) }
    }
}
