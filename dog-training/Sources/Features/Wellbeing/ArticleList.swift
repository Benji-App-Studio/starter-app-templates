import SwiftUI

/// The articles of one kind: the first as a full-colour hero card, the rest as rows with Biscuit,
/// the title, a line and the reading time.
struct ArticleList: View {
    let kind: ArticleKind

    @Environment(AppModel.self) private var model

    private var articles: [Article] { Library.articles.filter { $0.kind == kind } }

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            if let first = articles.first {
                NavigationLink(value: Route.article(first.id)) {
                    ArticleHero(article: first, fill: kind == .hygiene ? Theme.sectionSky : Theme.sectionMint,
                                isLocked: !model.entitled)
                }
                .buttonStyle(PressStyle())
                .padding(.bottom, Theme.Spacing.xs)
            }
            ForEach(articles.dropFirst()) { article in
                NavigationLink(value: Route.article(article.id)) {
                    HStack(spacing: Theme.Spacing.sm) {
                        ArtTile(pose: article.pose, fill: kind == .hygiene ? Theme.sky : Theme.mintSoft)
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
                            Image(systemName: "crown.fill").foregroundStyle(Theme.caramel)
                                .accessibilityLabel("Included with a subscription")
                        } else {
                            Image(systemName: "chevron.right").foregroundStyle(Theme.muted)
                        }
                    }
                    .padding(Theme.Spacing.sm)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
                    .contentShape(.rect(cornerRadius: Theme.Radius.row))
                }
                .buttonStyle(PressStyle())
            }
        }
    }
}
