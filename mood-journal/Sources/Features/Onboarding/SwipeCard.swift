import SwiftUI

/// One test as a tall card for the onboarding swipe stack.
struct SwipeCard: View {
    let test: TestDefinition

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Image(test.cover)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 220)
                .clipShape(.rect(cornerRadius: Theme.Radius.control))
                .accessibilityHidden(true)
            Text(test.title)
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
            Text(test.summary)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(test.tags, id: \.self) { TagPill(text: $0) }
            }
        }
        .card(padding: Theme.Spacing.md, radius: Theme.Radius.sheet)
        .shadow(color: Theme.shadow, radius: 16, y: 6)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Swipe right if it interests you, left to pass, or use the buttons below.")
    }
}
