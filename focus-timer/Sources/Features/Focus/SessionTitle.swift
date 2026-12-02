import SwiftUI

/// What the running session is, in a quiet colour, and its label under it.
struct SessionTitle: View {
    let title: String
    let label: String
    let tint: Color

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text(title)
                .font(Theme.Typeface.subheadline.weight(.medium))
                .foregroundStyle(tint)
            Text(label)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}
