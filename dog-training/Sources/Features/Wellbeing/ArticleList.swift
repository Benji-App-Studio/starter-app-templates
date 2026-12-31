import SwiftUI

/// The articles of one kind: the first with its scene, the rest as rows in one card.
struct ArticleList: View {
    let kind: ArticleKind

    @Environment(AppModel.self) private var model

    private var articles: [Article] { Library.articles.filter { $0.kind == kind } }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            if let first = articles.first {
                NavigationLink(value: Route.article(first.id)) {
                    ArticleHero(article: first, isLocked: !model.entitled)
                }
                .buttonStyle(PressStyle())
            }
            VStack(spacing: 0) {
                ForEach(articles.dropFirst()) { article in
                    if article != articles.dropFirst().first {
                        Divider().overlay(Theme.hairline).padding(.leading, Theme.Size.thumb + Theme.Spacing.sm)
                    }
                    NavigationLink(value: Route.article(article.id)) { row(article) }
                        .buttonStyle(PressStyle())
                }
            }
            .padding(.horizontal, Theme.Spacing.sm)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        }
    }

    private func row(_ article: Article) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            ArtTile(pose: article.pose, tint: .of(article))
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(article.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(article.summary)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                Text("\(article.minutes) min read")
                    .font(Theme.Typeface.small)
                    .foregroundStyle(Theme.muted)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            if !model.entitled {
                ProCrown()
            } else {
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.muted)
                    .accessibilityHidden(true)
            }
        }
        .padding(.vertical, Theme.Spacing.sm)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityValue(model.entitled ? "" : "Included with a subscription")
    }
}
