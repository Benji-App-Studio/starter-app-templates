import SwiftUI

/// The overall budget as a tick bar with "$X left out of $Y" (or how far over) underneath.
struct OverallBudget: View {
    @Environment(AppModel.self) private var model
    let budget: BudgetMath

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            TickBar(fraction: budget.isOver ? 1 : 1 - budget.fraction, isOver: budget.isOver)
            Group {
                if budget.isOver {
                    Text("\(Text(model.money(-budget.left)).foregroundStyle(Theme.over)) over \(Text(model.money(budget.available)).fontWeight(.bold))")
                } else {
                    Text("\(Text(model.money(budget.left)).foregroundStyle(Theme.positive)) left out of \(Text(model.money(budget.available)).fontWeight(.bold))")
                }
            }
            .font(Theme.Typeface.callout.monospacedDigit())
            .foregroundStyle(Theme.ink)
            .multilineTextAlignment(.center)
            if budget.carried != 0 {
                Text("Includes \(model.money(budget.carried, signed: true)) carried over")
                    .font(Theme.Typeface.footnote)
                    .foregroundStyle(Theme.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}
