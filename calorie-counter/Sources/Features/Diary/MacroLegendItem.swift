import SwiftUI

/// One column of the macro legend: the color key and name, then "62 / 113 g" in the gram face.
struct MacroLegendItem: View {
    let name: String
    let color: Color
    let eaten: Double
    let target: Double

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            HStack(spacing: Theme.Spacing.xs) {
                ColorKey(color: color)
                Text(name)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            Text("\(Text(Int(eaten.rounded()), format: .number).bold()) / \(Int(target)) g")
                .font(Theme.Typeface.grams)
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(name), \(Int(eaten.rounded())) of \(Int(target)) grams")
    }
}
