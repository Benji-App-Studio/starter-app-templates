import SwiftUI

/// One example account on the goals page: amount, a tick bar from `start` to `goal`, and the ends.
struct GoalTourCard: View {
    @Environment(AppModel.self) private var model
    let name: String
    let symbol: String
    let colorIndex: Int
    let value: Double
    let start: Double
    let goal: Double

    private var fraction: Double { (value - start) / (goal - start) }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.sm) {
                CategoryDisc(symbol: symbol, colorIndex: colorIndex, size: 28)
                Text(name)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Text(model.money(value))
                    .font(Theme.Typeface.callout.monospacedDigit())
                    .foregroundStyle(Theme.ink)
            }
            TickBar(fraction: fraction, height: Theme.Size.tickBar, color: Theme.color(colorIndex))
            HStack {
                Text(model.money(start))
                Spacer()
                Text(fraction, format: .percent.precision(.fractionLength(0)))
                Spacer()
                Text(model.money(goal))
            }
            .font(Theme.Typeface.footnote.monospacedDigit())
            .foregroundStyle(Theme.secondary)
        }
        .dashedCard()
        .accessibilityElement(children: .combine)
    }
}
