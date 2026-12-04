import SwiftData
import SwiftUI

/// One section: its art and intro, then the list of articles.
struct TopicView: View {
    @Environment(AppModel.self) private var model
    @Query private var reads: [ArticleRead]
    let section: ExploreSection

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                section.art.image
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: Theme.Size.hero)
                    .accessibilityHidden(true)
                Masthead(title: section.title, subtitle: section.intro)
                VStack(spacing: Theme.Spacing.sm) {
                    ForEach(section.articles) { article in
                        ArticleLink(article: article, section: section) {
                            LessonRow(article: article, isRead: reads.contains { $0.articleID == article.id },
                                      isLocked: !model.entitled && !section.isFree(article))
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
    }
}
