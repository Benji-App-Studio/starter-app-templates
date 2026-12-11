import SwiftData
import SwiftUI

/// Every hearted line, newest first. Tap to share, swipe or tap the heart to let it go.
struct FavoritesView: View {
    @Environment(FeedSettings.self) private var settings
    @Environment(\.modelContext) private var context
    @Query(sort: \Favorite.createdAt, order: .reverse) private var favorites: [Favorite]
    @Query private var customThemes: [CustomTheme]
    @State private var shared: SharedCard?

    var body: some View {
        Group {
            if favorites.isEmpty {
                ContentUnavailableView("No favorites yet", systemImage: "heart", description: Text("Tap the heart on a line you like, or double tap the card."))
            } else {
                List {
                    ForEach(favorites) { favorite in
                        LineRow(text: favorite.text, isFavorite: true) {
                            withAnimation(Motion.quick) { context.delete(favorite) }
                        }
                        .contentShape(.rect)
                        .onTapGesture {
                            shared = SharedCard(item: FeedItem(id: favorite.affirmationID, text: favorite.text),
                                                theme: settings.themeChoice.theme(at: 0, custom: customThemes))
                        }
                        .accessibilityAddTraits(.isButton)
                        .accessibilityHint("Opens sharing")
                    }
                    .onDelete { offsets in
                        for index in offsets { context.delete(favorites[index]) }
                    }
                }
                .profileList()
            }
        }
        .background(Theme.background)
        .navigationTitle("Favorites")
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(item: $shared) { ShareView(card: $0) }
        .sensoryFeedback(.impact(weight: .light), trigger: favorites.count)
    }
}
