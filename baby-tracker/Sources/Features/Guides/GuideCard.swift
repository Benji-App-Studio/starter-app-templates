import SwiftUI

/// An article in the list: the illustration on top of a card, then the title, a short excerpt and its tag.
struct GuideCard: View {
    let guide: Guide

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Color.clear
                .frame(height: 190)
                .frame(maxWidth: .infinity)
                .overlay {
                    Image(guide.art)
                        .resizable()
                        .scaledToFill()
                }
                .clipped()
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(guide.title)
                    .font(Theme.Typeface.cardTitle)
                    .foregroundStyle(Theme.ink)
                Text(guide.excerpt)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .lineSpacing(2)
                    .lineLimit(2)
                GuideTag(category: guide.category, minutes: guide.minutes)
                    .padding(.top, Theme.Spacing.xxs)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Theme.Spacing.lg)
        }
        .background(Theme.surface)
        .clipShape(.rect(cornerRadius: Theme.Radius.card))
        .contentShape(.rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
    }
}
