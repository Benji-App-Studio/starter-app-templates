import SwiftUI

/// An article: every page one after another on one scroll. Free users see the first page and an
/// invitation to subscribe.
struct ArticleView: View {
    let articleID: String

    @Environment(AppModel.self) private var model

    private var article: Article? { Library.article(articleID) }

    var body: some View {
        if let article {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text(article.title)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text("\(article.minutes) min read · Written by the \(AppConfig.name) team")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }
                    ForEach(Array(article.pages.enumerated()), id: \.offset) { index, page in
                        if model.entitled || index == 0 {
                            ArticleSection(page: page, fill: article.kind == .hygiene ? Theme.sky : Theme.mintSoft)
                        }
                    }
                    if !model.entitled {
                        VStack(spacing: Theme.Spacing.sm) {
                            Text("Read the rest with \(AppConfig.name) PRO")
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.ink)
                            PrimaryButton(title: "See plans") { model.presentPaywall() }
                        }
                        .card()
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
            }
            .scrollIndicators(.hidden)
            .background(Theme.background)
            .navigationTitle(article.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { FavoriteButton(id: article.id) }
            }
        }
    }
}
