import SwiftUI

/// One page of the testimonial carousel: the portraits, the quote and who said it.
struct StoryCard: View {
    let story: ShowcaseConfig.Story

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            BeforeAfterPair(pair: story.pair)
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("“\(story.quote)”")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(story.author)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Theme.surface)
        .clipShape(.rect(cornerRadius: Theme.Radius.row))
    }
}
