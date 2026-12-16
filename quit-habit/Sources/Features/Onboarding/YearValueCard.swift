import SwiftUI

/// One figure of the year ahead: a small illustration on a pastel tile, the figure and what it means.
struct YearValueCard: View {
    let art: Art
    let tint: Color
    let value: String
    let caption: String

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            art.image
                .resizable()
                .scaledToFit()
                .padding(Theme.Spacing.xs)
                .frame(width: Theme.Size.valueTile, height: Theme.Size.valueTile)
                .background(tint.opacity(0.18), in: .rect(cornerRadius: Theme.Radius.control))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(value)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Scale.label)
                Text(caption)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
        }
        .card(padding: Theme.Spacing.sm + Theme.Spacing.xxs)
        .accessibilityElement(children: .combine)
    }
}
