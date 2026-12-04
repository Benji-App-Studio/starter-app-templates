import SwiftUI

struct YearValueCard: View {
    let symbol: String
    let tint: Color
    let value: String
    let caption: String

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: symbol)
                .font(.title3.weight(.semibold))
                .foregroundStyle(tint)
                .frame(width: Theme.Size.goalIcon, height: Theme.Size.goalIcon)
                .background(tint.opacity(0.15), in: .circle)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(value)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .monospacedDigit()
                Text(caption)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
        }
        .card()
        .accessibilityElement(children: .combine)
    }
}
