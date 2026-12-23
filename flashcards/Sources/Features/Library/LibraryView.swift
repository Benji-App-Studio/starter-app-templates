import SwiftData
import SwiftUI

struct LibraryView: View {
    @Environment(Router.self) private var router
    @Query private var decks: [Deck]
    @State private var query = ""
    @State private var category: LibraryCategory?
    @State private var preview: StarterDeck?
    @State private var toast: ToastMessage?
    @State private var lastAdded: Deck?
    /// Carousel tiles widen with large text so deck titles wrap between words, not inside them.
    @ScaledMetric(relativeTo: .headline) private var tileWidth: CGFloat = 160

    private var addedIDs: Set<String> { Set(decks.compactMap(\.libraryID)) }

    private var results: [StarterDeck] {
        let needle = query.trimmingCharacters(in: .whitespaces)
        return StarterDecks.all.filter { deck in
            (category == nil || deck.category == category)
                && (needle.isEmpty || deck.title.localizedStandardContains(needle)
                    || deck.cards.contains { $0.front.localizedStandardContains(needle) || $0.back.localizedStandardContains(needle) })
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    Text("Ready-made decks, written by us. Add one and start studying.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .padding(.horizontal, Theme.Spacing.gutter)

                    chips

                    if !query.isEmpty || category != nil {
                        LazyVGrid(columns: [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible())],
                                  spacing: Theme.Spacing.sm) {
                            ForEach(results) { tile($0) }
                        }
                        .padding(.horizontal, Theme.Spacing.gutter)
                        if results.isEmpty {
                            ContentUnavailableView.search(text: query)
                        }
                    } else {
                        ForEach(LibraryCategory.allCases) { section in
                            carousel(section)
                        }
                    }
                }
                .padding(.bottom, Theme.Spacing.xl)
            }
            .background(Theme.background)
            .navigationTitle("\(AppConfig.name) library")
            .searchable(text: $query, prompt: "Search decks and words")
            .sheet(item: $preview) { deck in
                LibraryDeckPreview(deck: deck, isAdded: addedIDs.contains(deck.id)) { added in
                    lastAdded = added
                    toast = ToastMessage(text: "Deck added", actionTitle: "Open deck")
                }
            }
            .toast($toast) {
                if let lastAdded { router.open(lastAdded) }
            }
            .animation(Motion.step, value: category)
        }
    }

    private var chips: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Theme.Spacing.xs) {
                chip("All", isSelected: category == nil) { category = nil }
                ForEach(LibraryCategory.allCases) { item in
                    chip(item.rawValue, isSelected: category == item) { category = item }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
        }
        .scrollIndicators(.hidden)
        .haptic(.selection, trigger: category)
    }

    private func chip(_ title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: 40)
                .background(isSelected ? Theme.accent : Theme.surface, in: .capsule)
                .overlay { Capsule().strokeBorder(isSelected ? .clear : Theme.hairline) }
                .frame(minHeight: Theme.Size.tap)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func carousel(_ section: LibraryCategory) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            // "See all" moves under the title when both don't fit on one line at large text sizes.
            ViewThatFits(in: .horizontal) {
                HStack {
                    sectionTitle(section)
                    Spacer()
                    seeAll(section)
                }
                VStack(alignment: .leading, spacing: 0) {
                    sectionTitle(section)
                    seeAll(section)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            ScrollView(.horizontal) {
                HStack(spacing: Theme.Spacing.sm) {
                    ForEach(StarterDecks.all.filter { $0.category == section }) { tile($0).frame(width: min(tileWidth, 260)) }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
            }
            .scrollIndicators(.hidden)
        }
    }

    private func sectionTitle(_ section: LibraryCategory) -> some View {
        Text(section.rawValue).font(Theme.Typeface.title).foregroundStyle(Theme.ink)
    }

    private func seeAll(_ section: LibraryCategory) -> some View {
        Button { category = section } label: {
            Text("See all")
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.accent)
                .frame(minHeight: Theme.Size.tap)
                .contentShape(.rect)
        }
    }

    private func tile(_ deck: StarterDeck) -> some View {
        Button { preview = deck } label: {
            LibraryDeckTile(deck: deck, isAdded: addedIDs.contains(deck.id))
        }
        .buttonStyle(PressStyle())
    }
}
