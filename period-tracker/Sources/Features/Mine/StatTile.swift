import SwiftUI

/// A big number with its unit and a label under it.
struct StatTile: View {
    let value: String
    let unit: String
    let title: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                Text(unit)
                    .font(Theme.Typeface.small)
                    .foregroundStyle(Theme.muted)
            }
            Text(title)
                .font(Theme.Typeface.small)
                .foregroundStyle(Theme.muted)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.sm)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.small))
        .accessibilityElement(children: .combine)
    }
}
