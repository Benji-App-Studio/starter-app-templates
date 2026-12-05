import SwiftUI

/// Steps by part of the day.
struct ActiveTimesCard: View {
    let parts: [DayPart: Int]

    var body: some View {
        let total = max(1, parts.values.reduce(0, +))
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Active times")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            ForEach(DayPart.allCases) { part in
                let share = Double(parts[part] ?? 0) / Double(total)
                HStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: part.symbol)
                        .foregroundStyle(Theme.accent)
                        .frame(width: 24)
                    Text(part.title)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.ink)
                        .frame(width: 92, alignment: .leading)
                    Meter(value: share, tint: Theme.accent, height: 8)
                    Text(share.formatted(.percent.precision(.fractionLength(0))))
                        .font(Theme.Typeface.caption.monospacedDigit())
                        .foregroundStyle(Theme.secondary)
                        .frame(width: 44, alignment: .trailing)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .card()
    }
}
