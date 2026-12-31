import SwiftUI

/// One page of an article inside the scrolling article.
struct ArticleSection: View {
    let page: LessonPage
    let tint: TileTint
    /// The first section has the scene on top of the article for its picture.
    var showsArt = true

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            if showsArt, let pose = page.pose {
                ArtWindow(pose: pose, tint: tint, size: Theme.Size.stepArt, moves: true, floor: 0.88)
                    .frame(height: Theme.Size.articleArt)
                    .clipShape(.rect(cornerRadius: Theme.Radius.card))
                    .padding(.bottom, Theme.Spacing.xs)
            }
            Text(page.title)
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Text(page.text)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .lineSpacing(4)
            if let tip = page.tip { TipNote(text: tip) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
