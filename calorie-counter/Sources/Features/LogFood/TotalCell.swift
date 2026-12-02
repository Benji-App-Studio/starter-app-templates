import SwiftUI

/// One column of the live totals: a number over its name.
struct TotalCell: View {
    let value: String
    let name: String
    var key: Color?
    var isLarge = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(value)
                .font(isLarge ? Theme.Typeface.figure : Theme.Typeface.grams.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            HStack(spacing: Theme.Spacing.xxs) {
                if let key { ColorKey(color: key) }
                Text(name)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
