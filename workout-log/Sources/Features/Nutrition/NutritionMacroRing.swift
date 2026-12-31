import SwiftUI

/// One macro: its name, a small ring toward the day's target with the macro's glyph inside, and the
/// grams eaten against the target.
struct NutritionMacroRing: View {
    let title: String
    let symbol: String
    let grams: Double
    let target: Int
    let tint: Color

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text(title)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.muted)
            ProgressRing(value: target > 0 ? grams / Double(target) : 0, tint: tint, lineWidth: Theme.Size.ringStrokeSmall) {
                Image(systemName: symbol)
                    .font(Theme.Icon.row)
                    .foregroundStyle(tint)
            }
            .frame(width: Theme.Size.ringSmall, height: Theme.Size.ringSmall)
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.hair) {
                Text(Int(grams.rounded()), format: .number)
                    .font(Theme.Typeface.numeralSmall)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                Text("/ \(target) g")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .lineLimit(1)
            .minimumScaleFactor(Theme.Fit.number)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title): \(Int(grams.rounded())) of \(target) grams")
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
}
