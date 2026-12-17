import SwiftUI

/// A small magazine: one featured article, the rest in a two-column grid, a Saved shelf, then the
/// questions men ask most. The first articles are free; the rest open the upgrade.
struct LearnTab: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var filter: LearnFilter = .all

    private var articles: [Article] {
        ArticleLibrary.all.filter { article in
            switch filter {
            case .all: true
            case .saved: model.savedArticles.contains(article.id)
            case .category(let category): article.category == category
            }
        }
    }

    private var columns: [GridItem] {
        let count = typeSize.isAccessibilitySize ? 1 : 2
        return Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.md, alignment: .top), count: count)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    filters
                    if articles.isEmpty {
                        savedEmpty
                    } else {
                        if let first = articles.first {
                            entry(first) { FeaturedArticleCard(article: first, isLocked: isLocked(first)) }
                        }
                        LazyVGrid(columns: columns, alignment: .leading, spacing: Theme.Spacing.lg) {
                            ForEach(articles.dropFirst()) { article in
                                entry(article) { ArticleCard(article: article, isLocked: isLocked(article)) }
                            }
                        }
                    }
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text("Questions")
                            .font(Theme.Typeface.title2)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        ForEach(FAQLibrary.all) { item in
                            FAQRow(item: item)
                        }
                    }
                }
                .motion(Motion.quick, value: filter)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
            }
            .background(Theme.background)
            .navigationTitle("Learn")
            .navigationDestination(for: Article.self) { ArticleView(article: $0) }
            .sensoryFeedback(.selection, trigger: filter)
        }
    }

    private func isLocked(_ article: Article) -> Bool {
        article.isPremium && !model.entitled
    }

    /// A card that opens the article, or the upgrade when it is locked, with the bookmark on top.
    private func entry(_ article: Article, @ViewBuilder card: () -> some View) -> some View {
        ZStack(alignment: .topTrailing) {
            if isLocked(article) {
                Button { model.showUpgrade() } label: { card() }
                    .buttonStyle(PressStyle())
                    .accessibilityHint("Premium. Opens the upgrade.")
            } else {
                NavigationLink(value: article) { card() }
                    .buttonStyle(PressStyle())
            }
            BookmarkButton(articleID: article.id, onDark: true)
                .padding(Theme.Spacing.xxs)
        }
    }

    private var savedEmpty: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Image(decorative: "artBook")
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.object, height: Theme.Size.object)
            Text("Nothing saved yet")
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
            Text("Tap the bookmark on any article to keep it here.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.xl)
    }

    private var filters: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Theme.Spacing.xs) {
                chip("All", isOn: filter == .all) { filter = .all }
                ForEach(ArticleCategory.allCases) { item in
                    chip(item.rawValue, isOn: filter == .category(item)) { filter = .category(item) }
                }
                chip("Saved", symbol: "bookmark.fill", isOn: filter == .saved) { filter = .saved }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
        }
        .scrollIndicators(.hidden)
        .padding(.horizontal, -Theme.Spacing.gutter)
    }

    private func chip(_ title: String, symbol: String? = nil, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xxs) {
                if let symbol {
                    Image(systemName: symbol).font(Theme.Typeface.caption)
                }
                Text(title)
            }
            .font(Theme.Typeface.callout.weight(.semibold))
            .foregroundStyle(isOn ? Theme.onAccent : Theme.ink)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.tapTarget)
            .background(isOn ? Theme.accent : Theme.surface, in: .capsule)
        }
        .buttonStyle(PressStyle())
        .motion(Motion.quick, value: isOn)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
