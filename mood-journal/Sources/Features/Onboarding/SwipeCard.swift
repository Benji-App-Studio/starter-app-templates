import SwiftUI

/// One test as a tall card for the onboarding swipe stack.
struct SwipeCard: View {
    let test: TestDefinition

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Image(test.cover)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Size.swipeArt)
                .clipShape(.rect(cornerRadius: Theme.Radius.control))
                .padding(.bottom, Theme.Spacing.xxs)
                .accessibilityHidden(true)
            Text(test.title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            Text(test.summary)
                .font(Theme.Typeface.subheadline)
                .foregroundStyle(Theme.ink.opacity(0.85))
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: Theme.Spacing.xxs + 2) {
                ForEach(Array(test.tags.enumerated()), id: \.element) { index, tag in
                    TagPill(text: tag, tint: TagPill.tints[index % TagPill.tints.count])
                }
            }
            .padding(.top, Theme.Spacing.xxs)
        }
        .card(padding: Theme.Spacing.md, radius: Theme.Radius.sheet - 4)
        .shadow(color: Theme.shadow, radius: 16, y: 6)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Swipe right if it interests you, left to pass, or use the buttons below.")
    }
}
