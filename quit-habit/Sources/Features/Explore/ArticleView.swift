import SwiftData
import SwiftUI

/// An article, and "Mark as read" at the end. Reads win "First read" and "Curious explorer".
struct ArticleView: View {
    @Environment(Celebrations.self) private var celebrations
    @Environment(\.modelContext) private var context
    @Query private var reads: [ArticleRead]
    let article: Article

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                article.art.image
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: Theme.Size.hero)
                    .accessibilityHidden(true)
                Text(article.title)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text("\(article.minutes) min read · The \(AppConfig.name) team")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                ForEach(article.paragraphs, id: \.self) { paragraph in
                    Text(paragraph)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .lineSpacing(Theme.Spacing.xxs)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Group {
                if isRead {
                    Label("Read", systemImage: "checkmark.circle.fill")
                        .font(Theme.Typeface.labelStrong)
                        .foregroundStyle(Theme.mint)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                } else {
                    PrimaryButton(title: "Mark as read", action: markRead)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.sm)
            .background(Theme.background)
        }
        .sensoryFeedback(.success, trigger: isRead) { _, new in new }
    }

    private var isRead: Bool { reads.contains { $0.articleID == article.id } }

    private func markRead() {
        context.insert(ArticleRead(articleID: article.id))
        try? context.save()
        TrophyAwarder.award(.firstRead, in: context, celebrations: celebrations)
        if reads.count + 1 >= ProgramConfig.explorerArticles {
            TrophyAwarder.award(.curiousExplorer, in: context, celebrations: celebrations)
        }
    }
}
