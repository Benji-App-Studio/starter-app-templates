import SwiftData
import SwiftUI

/// The bundled decks as boxes: one shelf for each subject, or the results of a search on shelves of two.
struct LibraryView: View {
    @Environment(\.tabBarRoom) private var tabBarRoom
    @Environment(\.pageSize) private var page
    @Environment(Router.self) private var router
    @Query private var decks: [Deck]
    @State private var query = ""
    @FocusState private var isSearching: Bool
    @Namespace private var zoom

    private var addedIDs: Set<String> { Set(decks.compactMap(\.libraryID)) }

    private var needle: String { query.trimmingCharacters(in: .whitespaces) }

    private var results: [StarterDeck] {
        StarterDecks.all.filter { deck in
            deck.title.localizedStandardContains(needle) || deck.category.rawValue.localizedStandardContains(needle)
                || deck.cards.contains { $0.front.localizedStandardContains(needle) || $0.back.localizedStandardContains(needle) }
        }
    }

    var body: some View {
        @Bindable var router = router
        NavigationStack(path: $router.libraryPath) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text("Library")
                            .font(Theme.Typeface.statement)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        searchField
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    if needle.isEmpty {
                        ForEach(LibraryCategory.allCases) { shelf($0) }
                    } else if results.isEmpty {
                        EmptyStateView(art: "art-help", title: "Nothing for “\(needle)”",
                                       message: "Try a subject, a language or a word on a card.")
                    } else {
                        ForEach(rows(results)) { row in
                            boxes(row.decks, width: (page.width - Theme.Spacing.gutter * 2 - Theme.Spacing.lg) / 2, spacing: Theme.Spacing.lg)
                        }
                    }
                }
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, tabBarRoom)
            }
            .scrollDismissesKeyboard(.immediately)
            .background(Theme.background)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .navigationDestination(for: StarterDeck.self) { deck in
                LibraryDeckPreview(deck: deck)
                    .navigationTransition(.zoom(sourceID: deck.id, in: zoom))
            }
        }
    }

    private var searchField: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Theme.muted)
                .accessibilityHidden(true)
            TextField("Search decks and words", text: $query)
                .focused($isSearching)
                .submitLabel(.search)
                .autocorrectionDisabled()
            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Label("Clear search", systemImage: "xmark.circle.fill")
                        .labelStyle(.iconOnly)
                        .foregroundStyle(Theme.muted)
                        .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                        .contentShape(.rect)
                }
                .padding(.trailing, -Theme.Spacing.sm)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .frame(minHeight: 48)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        .contentShape(.rect)
        .onTapGesture { isSearching = true }
    }

    private func shelf(_ category: LibraryCategory) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            PageHeading(text: category.rawValue)
            ScrollView(.horizontal) {
                boxes(StarterDecks.all.filter { $0.category == category }, width: page.width * 0.36, spacing: Theme.Spacing.md)
                    .frame(minWidth: page.width, alignment: .leading)
            }
            .scrollIndicators(.hidden)
            .scrollClipDisabled()
        }
    }

    private func boxes(_ decks: [StarterDeck], width: CGFloat, spacing: CGFloat) -> some View {
        Shelf(items: decks, boxWidth: width, spacing: spacing) { deck in
            NavigationLink(value: deck) {
                DeckBox(cover: deck.cover, title: deck.title, width: width)
                    .matchedTransitionSource(id: deck.id, in: zoom)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("\(deck.title), \(deck.cards.count) cards\(addedIDs.contains(deck.id) ? ", in your boxes" : "")")
        } caption: { deck in
            LibraryCaption(deck: deck, isAdded: addedIDs.contains(deck.id))
        }
    }

    private struct Row: Identifiable {
        let decks: [StarterDeck]
        var id: String { decks[0].id }
    }

    private func rows(_ decks: [StarterDeck]) -> [Row] {
        stride(from: 0, to: decks.count, by: 2).map { Row(decks: Array(decks[$0..<min($0 + 2, decks.count)])) }
    }
}
