import SwiftUI

/// The run being closed: how long, and what it kept. Set on a sunken well, not raised.
struct RunSummary: View {
    let savings: Savings
    let habit: Habit
    let currency: QuitCurrency

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("This run")
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.secondary)
            Text(DurationText.long(savings.elapsed))
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text("\(currency.format(savings.money)) kept and \(habit.units(savings.units)) \(habit.avoidedLabel). None of that is undone.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.md)
        .background(Theme.sunken, in: .rect(cornerRadius: Theme.Radius.control))
        .accessibilityElement(children: .combine)
    }
}
