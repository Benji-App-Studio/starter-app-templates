import SwiftData
import SwiftUI

/// Every Daily Zen card the person bookmarked, newest first. Swipe to remove.
struct BookmarksView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \ZenBookmark.savedAt, order: .reverse) private var bookmarks: [ZenBookmark]

    var body: some View {
        Group {
            if bookmarks.isEmpty {
                ScrollView {
                    EmptyState(
                        art: "icon-star",
                        title: "No bookmarks yet",
                        message: "Tap the bookmark on a Daily Zen card to keep it here."
                    )
                    .padding(.horizontal, Theme.Spacing.gutter)
                }
            } else {
                List {
                    ForEach(bookmarks) { bookmark in
                        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                            Text(bookmark.text)
                                .font(Theme.Typeface.quote)
                                .foregroundStyle(Theme.ink)
                            Text(bookmark.author)
                                .font(Theme.Typeface.subheadline)
                                .foregroundStyle(Theme.secondary)
                        }
                        .padding(.vertical, Theme.Spacing.xs)
                        .swipeActions {
                            Button("Remove", systemImage: "trash", role: .destructive) {
                                context.delete(bookmark)
                            }
                        }
                        .contextMenu {
                            ShareLink(item: "\(bookmark.text)\n\(bookmark.author)")
                            Button("Remove", systemImage: "trash", role: .destructive) {
                                context.delete(bookmark)
                            }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
        }
        .background(Backdrop())
        .navigationTitle("Bookmarks")
        .navigationBarTitleDisplayMode(.inline)
    }
}
