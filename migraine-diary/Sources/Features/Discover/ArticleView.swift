import SwiftUI

/// One Insights article.
struct ArticleView: View {
    let article: Article

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                ArtPlate(name: article.cover, height: Theme.Size.heroArt, contentMode: .fill)
                ReadingBody(title: article.title, minutes: article.minutes, paragraphs: article.paragraphs,
                            action: article.action)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Size.tabBar + Theme.Spacing.xl)
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
    }
}
