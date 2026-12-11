import SwiftUI

/// Bundled articles by category, then the questions men ask most. The first articles are free;
/// the rest open the upgrade.
struct LearnTab: View {
    @Environment(AppModel.self) private var model
    @State private var category: ArticleCategory?

    private var articles: [Article] {
        ArticleLibrary.all.filter { category == nil || $0.category == category }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    filters
                    VStack(spacing: Theme.Spacing.sm) {
                        ForEach(articles) { article in
                            let locked = article.isPremium && !model.entitled
                            if locked {
                                Button { model.showUpgrade() } label: {
                                    ArticleCard(article: article, isLocked: true)
                                }
                                .buttonStyle(PressStyle())
                                .accessibilityHint("Premium. Opens the upgrade.")
                            } else {
                                NavigationLink(value: article) {
                                    ArticleCard(article: article, isLocked: false)
                                }
                                .buttonStyle(PressStyle())
                            }
                        }
                    }
                    .animation(Motion.quick, value: category)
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
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
            }
            .background(Theme.background)
            .navigationTitle("Learn")
            .navigationDestination(for: Article.self) { ArticleView(article: $0) }
            .sensoryFeedback(.selection, trigger: category)
        }
    }

    private var filters: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Theme.Spacing.xs) {
                chip("All", isOn: category == nil) { category = nil }
                ForEach(ArticleCategory.allCases) { item in
                    chip(item.rawValue, isOn: category == item) { category = item }
                }
            }
        }
        .scrollIndicators(.hidden)
    }

    private func chip(_ title: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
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
