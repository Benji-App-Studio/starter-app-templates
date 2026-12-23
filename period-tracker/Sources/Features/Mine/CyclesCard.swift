import SwiftUI

/// "My cycles": average cycle and period length, how much they vary, and the last few cycles as bars.
struct CyclesCard: View {
    let math: CycleMath
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            AdaptiveRow {
                Text("My cycles")
                    .font(Theme.Typeface.headline)
                if !typeSize.isAccessibilitySize { Spacer() }
                HStack(spacing: Theme.Spacing.xxs) {
                    Text("Report")
                        .font(Theme.Typeface.callout.weight(.semibold))
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                }
                .foregroundStyle(Theme.accent)
            }
            .foregroundStyle(Theme.ink)
            AdaptiveRow {
                StatTile(value: "\(math.averageCycle)", unit: "days", title: "Average cycle")
                StatTile(value: "\(math.averagePeriod)", unit: "days", title: "Average period")
                StatTile(value: math.variation.map { "±\(($0 + 1) / 2)" } ?? "–", unit: "days", title: "Variation")
            }
            .fixedSize(horizontal: false, vertical: true)
            if math.cycleLengths.isEmpty {
                Text(math.hasData
                     ? "Log your next period to see your first full cycle."
                     : "Log a period to start your statistics.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.leading)
            } else {
                CycleBars(lengths: Array(math.cycleLengths.suffix(6)), average: math.averageCycle)
            }
        }
        .card()
    }
}
