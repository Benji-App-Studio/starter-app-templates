import SwiftData
import SwiftUI

/// The front page: four quick actions, the collection carousel, recent work, pages suggested from
/// the onboarding answers, today's free page, quick pages and every collection.
struct HomeView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Query(sort: \Artwork.updatedAt, order: .reverse) private var works: [Artwork]
    @State private var preview: ColoringPage?
    @State private var book: PageCategory?
    @State private var sheet: HomeSheet?
    @State private var carouselID: String?

    private enum HomeSheet: String, Identifiable {
        case discover, categories, importer, collections, search, settings

        var id: String { rawValue }
    }

    private let tileWidth: CGFloat = 150

    private var suggested: [ColoringPage] {
        Library.suggested(for: model.choices(OnboardingConfig.artQuestionID))
    }

    /// Picked collections first, so the carousel opens on what the person said they like.
    private var carousel: [PageCategory] {
        let picks = model.choices(OnboardingConfig.artQuestionID)
        return Library.categories.filter { picks.contains($0.id) } + Library.categories.filter { !picks.contains($0.id) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                header
                quickActions
                whatsNew
                if !works.isEmpty {
                    section("My Recent Work") {
                        ForEach(works.prefix(8)) { work in
                            WorkCard(work: work) { model.canvasRequest = CanvasRequest(source: .work(work.id)) }
                                .frame(width: tileWidth)
                        }
                    }
                }
                section("Suggested For You") {
                    ForEach(suggested) { page in
                        PageTile(page: page) { preview = page }
                            .frame(width: tileWidth)
                    }
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    SectionTitle(title: "Daily Free Coloring")
                    DailyCard(page: Library.daily()) { preview = Library.daily() }
                        .padding(.horizontal, Theme.Spacing.gutter)
                }
                if let quick = Library.category(LibraryConfig.quickCollectionID) {
                    section("5-Minute Colorings") {
                        ForEach(quick.pages) { page in
                            PageTile(page: page) { preview = page }
                                .frame(width: tileWidth)
                        }
                    }
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    SectionTitle(title: "Featured Collections") { sheet = .collections }
                    row {
                        ForEach(Library.categories) { category in
                            CollectionCover(category: category) { book = category }
                                .frame(width: tileWidth)
                        }
                    }
                }
            }
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.section)
        }
        .background(Theme.background)
        .sheet(item: $preview) { page in
            PagePreviewSheet(page: page)
        }
        .sheet(item: $book) { category in
            BookSheet(category: category)
        }
        .sheet(item: $sheet) { item in
            switch item {
            case .discover: DiscoverSheet()
            case .categories: CategoriesSheet()
            case .importer: ImportSheet()
            case .collections: AllCollectionsSheet()
            case .search: SearchSheet()
            case .settings: SettingsView()
            }
        }
    }

    private var header: some View {
        HStack(spacing: Theme.Spacing.xs) {
            BloomMark(size: 36)
            Text(AppConfig.name)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            CircleButton(systemImage: "magnifyingglass", label: "Search the library") { sheet = .search }
            CircleButton(systemImage: "ellipsis", label: "Settings") { sheet = .settings }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
    }

    /// Two by two; one column at the accessibility sizes so every label is read in full.
    @ViewBuilder private var quickActions: some View {
        let discover = QuickAction(title: "Discover", systemImage: "lightbulb") { sheet = .discover }
        let categories = QuickAction(title: "Categories", systemImage: "safari", showsChevron: true) { sheet = .categories }
        let importer = QuickAction(title: "Import", systemImage: "photo.on.rectangle") { sheet = .importer }
        let blank = QuickAction(title: "Blank Canvas", systemImage: "pencil.tip") {
            model.canvasRequest = CanvasRequest(source: .blank)
        }
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(spacing: Theme.Spacing.sm) {
                    discover
                    categories
                    importer
                    blank
                }
            } else {
                Grid(horizontalSpacing: Theme.Spacing.sm, verticalSpacing: Theme.Spacing.sm) {
                    GridRow {
                        discover
                        categories
                    }
                    GridRow {
                        importer
                        blank
                    }
                }
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
    }

    private var whatsNew: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionTitle(title: "What's New")
            ScrollView(.horizontal) {
                LazyHStack(spacing: Theme.Spacing.sm) {
                    ForEach(carousel) { category in
                        CollectionCard(category: category) { book = category }
                            .containerRelativeFrame(.horizontal) { width, _ in max(width - Theme.Spacing.gutter * 2 - 28, 200) }
                            .id(category.id)
                    }
                }
                .scrollTargetLayout()
                .padding(.horizontal, Theme.Spacing.gutter)
            }
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $carouselID)
            .scrollIndicators(.hidden)

            HStack(spacing: Theme.Spacing.xs) {
                ForEach(carousel) { category in
                    Circle()
                        .fill(category.id == (carouselID ?? carousel.first?.id) ? Theme.accent : Theme.muted.opacity(0.4))
                        .frame(width: 7, height: 7)
                }
            }
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.vertical, Theme.Spacing.xs)
            .background(Theme.well, in: .capsule)
            .frame(maxWidth: .infinity)
            .animation(Motion.quick, value: carouselID)
            .accessibilityHidden(true)
        }
    }

    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionTitle(title: title)
            row(content: content)
        }
    }

    private func row(@ViewBuilder content: () -> some View) -> some View {
        ScrollView(.horizontal) {
            LazyHStack(alignment: .top, spacing: Theme.Spacing.sm) {
                content()
            }
            .padding(.horizontal, Theme.Spacing.gutter)
        }
        .scrollIndicators(.hidden)
    }
}
