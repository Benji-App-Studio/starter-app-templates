import SwiftUI

/// Every page, by collection. Chips along the top pick a collection, Favorites or All; pages sit
/// in a two-column grid. Tapping one opens its preview sheet.
struct LibraryView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var preview: ColoringPage?
    @State private var showsSearch = false

    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.md), count: dynamicTypeSize.isAccessibilitySize ? 1 : 2)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                HStack {
                    Text("Library")
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    CircleButton(systemImage: "magnifyingglass", label: "Search the library") { showsSearch = true }
                }
                .padding(.horizontal, Theme.Spacing.gutter)

                chips

                Group {
                    switch model.libraryFilter {
                    case .all:
                        ForEach(Library.categories) { category in
                            section(category.title, pages: category.pages)
                        }
                    case .favorites:
                        let pages = Library.pages.filter(model.isFavorite)
                        if pages.isEmpty {
                            ContentUnavailableView {
                                Label("No favorites yet", systemImage: "heart")
                            } description: {
                                Text("Tap the heart on a page to keep it here.")
                            } actions: {
                                Button("Browse all pages") { model.libraryFilter = .all }
                            }
                            .padding(.top, Theme.Spacing.section)
                        } else {
                            grid(pages)
                        }
                    case .category(let id):
                        if let category = Library.category(id) {
                            Text(category.blurb)
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.secondary)
                            grid(category.pages)
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
            }
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.section)
        }
        .background(Theme.background)
        .animation(Motion.step, value: model.libraryFilter)
        .sensoryFeedback(.selection, trigger: model.libraryFilter)
        .sheet(item: $preview) { page in
            PagePreviewSheet(page: page)
        }
        .sheet(isPresented: $showsSearch) {
            SearchSheet()
        }
    }

    private var chips: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                HStack(spacing: Theme.Spacing.xs) {
                    FilterChip(title: "All", isSelected: model.libraryFilter == .all) { model.libraryFilter = .all }
                        .id(LibraryFilter.all)
                    FilterChip(title: "Favorites", systemImage: "heart.fill", isSelected: model.libraryFilter == .favorites) {
                        model.libraryFilter = .favorites
                    }
                    .id(LibraryFilter.favorites)
                    ForEach(Library.categories) { category in
                        FilterChip(title: category.title, isSelected: model.libraryFilter == .category(category.id)) {
                            model.libraryFilter = .category(category.id)
                        }
                        .id(LibraryFilter.category(category.id))
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
            }
            .scrollIndicators(.hidden)
            .onChange(of: model.libraryFilter, initial: true) { _, filter in
                proxy.scrollTo(filter, anchor: .center)
            }
        }
    }

    private func section(_ title: String, pages: [ColoringPage]) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(title)
                .font(Theme.Typeface.section)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            grid(pages)
        }
    }

    private func grid(_ pages: [ColoringPage]) -> some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: Theme.Spacing.md) {
            ForEach(pages) { page in
                PageTile(page: page) { preview = page }
            }
        }
    }
}
