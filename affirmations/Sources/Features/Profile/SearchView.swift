import SwiftData
import SwiftUI

/// Search the library by word. Free accounts search the free topics.
struct SearchView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query(sort: \Favorite.createdAt, order: .reverse) private var favorites: [Favorite]
    @State private var query = ""
    @State private var showsPaywall = false

    private var favoriteIDs: Set<String> { Set(favorites.map(\.affirmationID)) }

    private var results: [FeedItem] {
        let text = query.trimmingCharacters(in: .whitespaces)
        guard text.count >= 2 else { return [] }
        let profile = model.profile
        return AffirmationLibrary.all.lazy
            .filter { model.entitled || LibraryCategory.with(id: $0.category)?.isFree == true }
            .filter { !$0.needsName || profile.hasName }
            .filter { $0.audience == nil || $0.audience == profile.gender }
            .map { FeedItem(id: $0.id, text: $0.rendered(name: profile.trimmedName)) }
            .filter { $0.text.localizedStandardContains(text) }
            .prefix(60)
            .map { $0 }
    }

    var body: some View {
        List {
            if query.trimmingCharacters(in: .whitespaces).count < 2 {
                ContentUnavailableView("Search the library", systemImage: "magnifyingglass", description: Text("Type a word, like \"rest\" or \"enough\"."))
                    .listRowBackground(Color.clear)
            } else if results.isEmpty {
                ContentUnavailableView.search(text: query)
                    .listRowBackground(Color.clear)
            } else {
                ForEach(results) { item in
                    LineRow(text: item.text, caption: topicTitle(for: item.id), isFavorite: favoriteIDs.contains(item.id)) {
                        FavoriteActions.toggle(id: item.id, text: item.text, favorites: favorites, in: context)
                    }
                }
            }
            if !model.entitled {
                Button { showsPaywall = true } label: {
                    Label("Premium searches all \(LibraryCategory.all.count) topics", systemImage: "lock.open")
                }
            }
        }
        .profileList()
        .navigationTitle("Search")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Words in an affirmation")
        .paywallSheet(isPresented: $showsPaywall)
        .sensoryFeedback(.impact(weight: .light), trigger: favorites.count)
    }

    private func topicTitle(for id: String) -> String? {
        AffirmationLibrary.line(id: id).flatMap { LibraryCategory.with(id: $0.category)?.title }
    }
}
