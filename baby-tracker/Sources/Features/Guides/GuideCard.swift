import SwiftUI

/// An article in the list: a big rounded illustration, the serif title, a three-line excerpt and its tag.
struct GuideCard: View {
    let guide: Guide

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Color.clear
                .frame(height: 220)
                .frame(maxWidth: .infinity)
                .overlay {
                    Image(guide.art)
                        .resizable()
                        .scaledToFill()
                }
                .clipShape(.rect(cornerRadius: 10))
                .contentShape(.rect(cornerRadius: 10))
                .accessibilityHidden(true)
                .padding(.bottom, Theme.Spacing.xxs)
            Text(guide.title)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            Text(guide.excerpt)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink.opacity(0.8))
                .lineSpacing(3)
                .lineLimit(3)
                .multilineTextAlignment(.leading)
            GuideTag(category: guide.category, minutes: guide.minutes)
                .padding(.top, Theme.Spacing.xxs)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}
