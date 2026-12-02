import SwiftUI

/// The run being closed: how long, what it kept and the milestones it reached. Set on a sunken
/// well, not raised.
struct RunSummary: View {
    let savings: Savings
    let reached: [Milestone]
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
                .minimumScaleFactor(Theme.Scale.title)
            Text("\(currency.format(savings.money)) kept and \(habit.units(savings.units)) \(habit.avoidedLabel).")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
            Label(milestoneLine, systemImage: "flag")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.md)
        .background(Theme.sunken, in: .rect(cornerRadius: Theme.Radius.control))
        .accessibilityElement(children: .combine)
    }

    private var milestoneLine: String {
        guard let last = reached.last else { return "No milestone yet; the first is at \(Milestone.all[0].title)." }
        let count = reached.count == 1 ? "1 milestone" : "\(reached.count) milestones"
        return "\(count) reached, up to \(last.title)."
    }
}
