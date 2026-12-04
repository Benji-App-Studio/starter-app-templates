import SwiftUI

/// One weigh-in: the date and the weight, with the change from the one before.
struct WeighInRow: View {
    let entry: BodyWeightEntry
    let previousKg: Double?
    let units: WeightUnit

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: "scalemass.fill")
                .font(Theme.Icon.cell)
                .foregroundStyle(Theme.select)
                .frame(width: Theme.Size.iconCell, height: Theme.Size.iconCell)
                .background(Theme.selectTint, in: .rect(cornerRadius: Theme.Radius.table))
                .accessibilityHidden(true)
            Text(Formats.relativeDate(entry.date))
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
            Spacer(minLength: Theme.Spacing.sm)
            VStack(alignment: .trailing, spacing: Theme.Spacing.hair) {
                Text(Formats.weight(entry.kg, units))
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .monospacedDigit()
                if let change {
                    Text(change)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .monospacedDigit()
                }
            }
        }
        .padding(Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.row)
        .cardBackground()
        .accessibilityElement(children: .combine)
    }

    private var change: String? {
        guard let previousKg else { return nil }
        let delta = units.display(entry.kg) - units.display(previousKg)
        guard abs(delta) >= 0.05 else { return "No change" }
        return (delta > 0 ? "+" : "−") + Formats.weightValue(units.toKilograms(abs(delta)), units) + " \(units.rawValue)"
    }
}
