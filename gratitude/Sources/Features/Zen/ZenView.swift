import SwiftData
import SwiftUI

/// The third tab: today's quote, a thank-you note to send, a line of motivation and a kinder thought.
/// Each card can be shared, kept in an affirmation folder or bookmarked.
struct ZenView: View {
    @Query(sort: \ZenBookmark.savedAt, order: .reverse) private var bookmarks: [ZenBookmark]
    @State private var toast: Toast?
    @State private var isShown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                        .font(Theme.Typeface.subheadline.weight(.medium))
                        .foregroundStyle(Theme.secondary)
                    ForEach(Array(ZenCard.cards().enumerated()), id: \.element.id) { index, card in
                        ZenCardView(card: card, toast: $toast)
                            .opacity(isShown ? 1 : 0)
                            .offset(y: isShown || reduceMotion ? 0 : Motion.rise)
                            .animation(Motion.staggered(index), value: isShown)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .background(Backdrop())
            .tabHeader("Daily Zen")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        BookmarksView()
                    } label: {
                        Image(systemName: bookmarks.isEmpty ? "bookmark" : "bookmark.fill")
                    }
                    .accessibilityLabel("Bookmarks, \(bookmarks.count)")
                }
            }
            .toast($toast)
            .onAppear { isShown = true }
        }
    }
}
