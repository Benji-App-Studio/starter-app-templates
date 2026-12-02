import SwiftUI

/// One line of the week board: the figure set large, what it is, how it stands against its target
/// in words, and a meter toward that target.
struct WeekBoardRow: View {
    let label: String
    let value: String
    var unit: String?
    let comparison: String
    /// Past the target: the comparison reads in amber, and its words say "over".
    var isAhead = false
    let fraction: Double

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            AdaptiveRow {
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xxs) {
                    Text(value)
                        .font(Theme.Typeface.numeralMedium)
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText())
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Fit.number)
                    if let unit {
                        Text(unit)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                            .lineLimit(1)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } trailing: {
                VStack(alignment: .trailing, spacing: Theme.Spacing.hair) {
                    Text(label)
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.ink)
                    Text(comparison)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(isAhead ? Theme.accent : Theme.muted)
                        .multilineTextAlignment(.trailing)
                        .lineLimit(2)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            Meter(fraction: fraction)
        }
        .padding(Theme.Spacing.md)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue("\(value) \(unit ?? ""), \(comparison)")
    }
}
