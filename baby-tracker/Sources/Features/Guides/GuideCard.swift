import SwiftUI

/// An article card: illustration, category tag, title, summary and reading time.
struct GuideCard: View {
    let guide: Guide

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Image(guide.art)
                .resizable()
                .scaledToFill()
                .frame(height: 170)
                .frame(maxWidth: .infinity)
                .clipped()
                .contentShape(.rect)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                GuideTag(category: guide.category, minutes: guide.minutes)
                Text(guide.title)
                    .font(Theme.Typeface.cardTitle)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                Text(guide.summary)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.leading)
            }
            .padding(Theme.Spacing.md)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
        .accessibilityElement(children: .combine)
    }
}
