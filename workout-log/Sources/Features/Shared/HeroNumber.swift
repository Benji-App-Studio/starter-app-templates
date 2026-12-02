import SwiftUI

/// A scoreboard number with its unit and a caption under it: volume, the heaviest set, records.
struct HeroNumber: View {
    let value: String
    var unit: String?
    let caption: String
    var tint: Color = Theme.ink

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                Text(value)
                    .font(Theme.Typeface.numeral)
                    .foregroundStyle(tint)
                    .contentTransition(.numericText())
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Fit.number)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                if let unit {
                    Text(unit)
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.muted)
                }
            }
            Text(caption)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
