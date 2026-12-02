import SwiftUI

/// One macro on the plan card: its color key and name, then the grams a day in the gram face.
struct PlanMacroLine: View {
    let name: String
    let grams: Double
    let color: Color

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ColorKey(color: color)
            Text(name)
                .font(Theme.Typeface.headline.weight(.heavy))
            Spacer(minLength: Theme.Spacing.xs)
            Text("\(Int(grams)) g")
                .font(Theme.Typeface.grams)
                .monospacedDigit()
                .contentTransition(.numericText(value: grams))
        }
        .foregroundStyle(Theme.ink)
        .padding(.vertical, Theme.Spacing.xs)
        .accessibilityElement(children: .combine)
    }
}
