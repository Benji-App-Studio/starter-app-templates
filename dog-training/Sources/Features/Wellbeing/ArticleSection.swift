import SwiftUI

/// One page of an article inside the scrolling article.
struct ArticleSection: View {
    let page: LessonPage
    let fill: Color

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            if let pose = page.pose {
                ArtTile(pose: pose, fill: fill, size: Theme.Size.stepArt)
                    .frame(maxWidth: .infinity)
            }
            Text(page.title)
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Text(page.text)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .lineSpacing(4)
            if let tip = page.tip {
                Label(tip, systemImage: "lightbulb.fill")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                    .padding(Theme.Spacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.caramelSoft, in: .rect(cornerRadius: Theme.Radius.row))
            }
        }
    }
}
