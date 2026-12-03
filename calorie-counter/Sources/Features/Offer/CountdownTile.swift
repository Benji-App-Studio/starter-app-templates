import SwiftUI

/// One white tile of the offer countdown: a two-digit number over its unit.
struct CountdownTile: View {
    let value: Int
    let unit: String

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text(value, format: .number.precision(.integerLength(2)))
                .font(Theme.Typeface.number)
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText(countsDown: true))
            Text(unit)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity, minHeight: 72)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.tile))
        .accessibilityElement(children: .combine)
    }
}
