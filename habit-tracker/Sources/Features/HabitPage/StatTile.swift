import SwiftUI

/// A small card with one number and what it means: the icon on a pastel chip, the number large with
/// its unit small beside it, and the label underneath.
struct StatTile: View {
    let title: String
    let value: String
    var unit: String?
    var image: String?
    var symbol: String?
    var color: HabitColor = .peach

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Group {
                if let image {
                    Image(image).resizable().scaledToFit()
                } else if let symbol {
                    Image(systemName: symbol).resizable().scaledToFit().foregroundStyle(color.solid)
                }
            }
            .frame(width: Theme.Size.flame, height: Theme.Size.flame)
            .frame(width: Theme.Size.cardButton - Theme.Spacing.xxs, height: Theme.Size.cardButton - Theme.Spacing.xxs)
            .background(color.tint, in: .rect(cornerRadius: Theme.Radius.small))
            .accessibilityHidden(true)
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xxs) {
                Text(value)
                    .font(Theme.Typeface.numeralSmall)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                if let unit {
                    Text(unit)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            Text(title)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
        .accessibilityElement(children: .combine)
    }
}
