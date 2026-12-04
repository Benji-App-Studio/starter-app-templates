import SwiftUI

/// The big number of a ruler page with its small unit: "57.0 kg", "5′9″".
struct HeroValue: View {
    let value: String
    var unit: String?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xxs) {
            Text(value)
                .font(Theme.Typeface.numeral)
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
                .animation(Motion.quick, value: value)
            if let unit {
                Text(unit)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.muted)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(Theme.Fit.hero)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}
