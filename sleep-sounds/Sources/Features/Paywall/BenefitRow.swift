import SwiftUI

/// What is included: a symbol in a fixed column, a title and one line.
struct BenefitRow: View {
    let benefit: Benefit

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
            Image(systemName: benefit.symbol)
                .font(Theme.Typeface.headline.weight(.bold))
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .foregroundStyle(Theme.moon)
                .frame(width: Theme.Size.symbolColumn)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(benefit.title)
                    .font(Theme.Typeface.cardTitle)
                    .foregroundStyle(Theme.onSky)
                Text(benefit.body)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.onSky.opacity(0.8))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
