import SwiftUI

/// A small tile with an icon, a value and a caption.
struct MetricChip: View {
    let symbol: String
    let tint: Color
    let value: String
    let caption: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Image(systemName: symbol)
                .font(.callout.weight(.semibold))
                .foregroundStyle(tint)
            Text(value)
                .font(Theme.Typeface.number)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
                .lineLimit(1)
            Text(caption)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .lineLimit(1)
        }
        .padding(Theme.Spacing.sm)
        .frame(minWidth: Theme.Size.chipMin, alignment: .leading)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        .accessibilityElement(children: .combine)
    }
}
