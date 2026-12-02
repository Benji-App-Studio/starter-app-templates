import SwiftUI

/// One trigger: its symbol, its name, how many cravings it set off, and a thin bar against the
/// most common one. The most common carries the accent; the rest stay neutral.
struct TriggerShareRow: View {
    let triggerID: String?
    let count: Int
    let share: Double
    let isTop: Bool

    var body: some View {
        let label = CravingTrigger.label(for: triggerID) ?? "Not named"
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: CravingTrigger.symbol(for: triggerID) ?? "wind")
                .font(.callout)
                .foregroundStyle(Theme.secondary)
                .frame(width: Theme.Size.symbol)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                    Text(label)
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.ink)
                    Spacer(minLength: Theme.Spacing.xs)
                    Text(count, format: .number)
                        .font(Theme.Typeface.labelStrong)
                        .foregroundStyle(Theme.ink)
                        .monospacedDigit()
                }
                MeterBar(value: share, tint: isTop ? Theme.accent : Theme.chartRest, height: Theme.Size.thinBar)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue(Text("^[\(count) craving](inflect: true)"))
    }
}
