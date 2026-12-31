import SwiftUI

/// An article: its scene, then every page one after another on one scroll. Free users see the first page
/// and an invitation to subscribe.
struct ArticleView: View {
    let articleID: String

    @Environment(AppModel.self) private var model

    private var article: Article? { Library.article(articleID) }

    var body: some View {
        if let article {
            SceneSheet(pose: article.pose) {
                VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text(article.title)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text("\(article.minutes) min read · Written by the \(AppConfig.name) team")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    ForEach(Array(article.pages.enumerated()), id: \.offset) { index, page in
                        if model.entitled || index == 0 {
                            ArticleSection(page: page, tint: .at(index + 1), showsArt: index > 0)
                        }
                    }
                    if !model.entitled {
                        VStack(spacing: Theme.Spacing.sm) {
                            Text("Read the rest with \(AppConfig.name) PRO")
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.ink)
                                .multilineTextAlignment(.center)
                            PrimaryButton(title: "See plans") { model.presentPaywall() }
                        }
                        .frame(maxWidth: .infinity)
                        .card()
                    }
                }
            }
            .scenePageBar(title: article.title, favoriteID: article.id)
        }
    }
}
