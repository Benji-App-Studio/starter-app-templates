import SwiftData
import SwiftUI

/// The Explore tab: sections of illustrated articles. The first article of each section is free.
struct ExploreView: View {
    @Environment(AppModel.self) private var model
    @Query private var reads: [ArticleRead]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                    Masthead(title: "Explore", subtitle: "\(reads.count) of \(ExploreLibrary.allArticles.count) articles read")
                    ForEach(ExploreLibrary.sections) { section in
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            NavigationLink(value: section) {
                                SectionTitle(title: section.title, accessory: "See all")
                            }
                            .buttonStyle(PressStyle())
                            ScrollView(.horizontal) {
                                HStack(spacing: Theme.Spacing.sm) {
                                    ForEach(section.articles) { article in
                                        ArticleLink(article: article, section: section) {
                                            ArticleCard(article: article, isRead: isRead(article), isLocked: isLocked(article, in: section))
                                        }
                                    }
                                }
                                .padding(.horizontal, Theme.Spacing.gutter)
                            }
                            .scrollIndicators(.hidden)
                            .scrollClipDisabled()
                            .padding(.horizontal, -Theme.Spacing.gutter)
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
            .scrollBounceBehavior(.basedOnSize)
            .background(Theme.background)
            .statusBarScrim()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: ExploreSection.self) { TopicView(section: $0) }
            .navigationDestination(for: Article.self) { ArticleView(article: $0) }
        }
    }

    private func isRead(_ article: Article) -> Bool {
        reads.contains { $0.articleID == article.id }
    }

    private func isLocked(_ article: Article, in section: ExploreSection) -> Bool {
        !model.entitled && !section.isFree(article)
    }
}
