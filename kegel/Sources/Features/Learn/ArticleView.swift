import SwiftUI

/// A full article: cover, title, then its sections.
struct ArticleView: View {
    let article: Article

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                ArtPlate(name: article.cover, height: Theme.Size.heroArt)
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("\(article.category.rawValue.uppercased()) · \(article.minutes) MIN READ")
                        .font(Theme.Typeface.badge)
                        .foregroundStyle(Theme.accent)
                    Text(article.title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                }
                ForEach(article.sections, id: \.self) { section in
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        if let heading = section.heading {
                            Text(heading)
                                .font(Theme.Typeface.title3)
                                .foregroundStyle(Theme.ink)
                                .accessibilityAddTraits(.isHeader)
                        }
                        Text(section.body)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.ink.opacity(0.85))
                            .lineSpacing(Theme.Spacing.xxs)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                InfoNote(text: "General information, not medical advice. See a doctor about any symptoms.")
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.section)
        }
        .background(Theme.background)
        .toolbarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                BookmarkButton(articleID: article.id)
            }
        }
    }
}
