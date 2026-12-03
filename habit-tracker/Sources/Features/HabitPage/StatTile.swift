import SwiftUI

/// A small card with one number and what it means.
struct StatTile: View {
    let title: String
    let value: String
    var image: String?
    var symbol: String?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Group {
                if let image {
                    Image(image).resizable().scaledToFit()
                } else if let symbol {
                    Image(systemName: symbol).resizable().scaledToFit().foregroundStyle(Theme.accent)
                }
            }
            .frame(width: Theme.Size.flame + Theme.Spacing.xxs, height: Theme.Size.flame + Theme.Spacing.xxs)
            .accessibilityHidden(true)
            Text(value)
                .font(Theme.Typeface.numeralSmall)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(title)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .lineLimit(2)
        }
        .card()
        .accessibilityElement(children: .combine)
    }
}
