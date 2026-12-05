import SwiftUI

/// "My cycles": average cycle and period length, how much they vary, and the last few cycles as bars.
struct CyclesCard: View {
    let math: CycleMath

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack {
                Text("My cycles")
                    .font(Theme.Typeface.headline)
                Spacer()
                Text("Report")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.accent)
            }
            .foregroundStyle(Theme.ink)
            HStack(spacing: Theme.Spacing.sm) {
                StatTile(value: "\(math.averageCycle)", unit: "days", title: "Average cycle")
                StatTile(value: "\(math.averagePeriod)", unit: "days", title: "Average period")
                StatTile(value: math.variation.map { "±\(($0 + 1) / 2)" } ?? "–", unit: "days", title: "Variation")
            }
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
