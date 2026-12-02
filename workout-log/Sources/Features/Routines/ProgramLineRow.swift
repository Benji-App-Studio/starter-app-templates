import SwiftUI

/// A line of the program card: order number, exercise and muscle, target sets and last time's top set.
struct ProgramLineRow: View {
    let line: ProgramLine
    let units: WeightUnit

    private var lastText: String {
        guard let top = line.lastTop else { return "Not logged yet" }
        guard top.weightKg != nil else { return "Last \(Formats.count(top.reps ?? 0, "rep"))" }
        return "Last \(Formats.set(top.weightKg, top.reps, units))"
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Text(line.id + 1, format: .number)
                .font(Theme.Typeface.numeralSmall)
                .foregroundStyle(Theme.muted)
                .frame(width: Theme.Size.iconCell)
            AdaptiveRow {
                VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                    Text(line.name)
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(2)
                    Text(line.muscle.rawValue)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } trailing: {
                VStack(alignment: .trailing, spacing: Theme.Spacing.hair) {
                    Text(Formats.count(line.targetSets, "set"))
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.ink)
                        .monospacedDigit()
                    Text(lastText)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .monospacedDigit()
                }
                .fixedSize()
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.xs)
        .frame(minHeight: Theme.Size.row)
        .accessibilityElement(children: .combine)
    }
}
