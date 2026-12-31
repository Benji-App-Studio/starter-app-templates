import SwiftUI

/// One fact on the "almost ready" page: a yellow disc with a number, and what it counts.
struct PlanFact: View {
    let value: String
    let label: String

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Text(value)
                .font(Theme.Typeface.stat.monospacedDigit())
                .foregroundStyle(Theme.onSun)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(width: Theme.Size.factDisc, height: Theme.Size.factDisc)
                .background(Theme.sun, in: .circle)
            Text(label)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
        .accessibilityElement(children: .combine)
    }
}
